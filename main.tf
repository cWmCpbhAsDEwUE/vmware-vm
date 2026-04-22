# Look up the vSphere datacenter by name so child resources can reference its ID
data "vsphere_datacenter" "datacenter" {
  name = var.data-center
}

# Data source to fetch the ESXi cluster; provides the resource pool ID used by the VM
data "vsphere_compute_cluster" "cluster" {
  name          = var.vmcluster-name
  datacenter_id = data.vsphere_datacenter.datacenter.id
}

# Data source to fetch the datastore where VM files (vmdk, vmx) will be stored
data "vsphere_datastore" "datastore" {
  name          = var.data-store
  datacenter_id = data.vsphere_datacenter.datacenter.id
}

# Data source to fetch the port group / network the VM NIC will connect to
data "vsphere_network" "network" {
  name          = var.vm-network
  datacenter_id = data.vsphere_datacenter.datacenter.id
}

# Look up the source VM template; inherits guest_id, scsi_type, firmware, and uuid from it
data "vsphere_virtual_machine" "template" {
  name          = var.vm-template
  datacenter_id = data.vsphere_datacenter.datacenter.id
}


# Resource to create the Windows VM by cloning the template and running sysprep/customization
resource "vsphere_virtual_machine" "windows_vm" {
  name                       = var.vm-guest-name
  resource_pool_id           = data.vsphere_compute_cluster.cluster.resource_pool_id
  datastore_id               = data.vsphere_datastore.datastore.id
  wait_for_guest_net_timeout = 30 # seconds to wait for VMware tools to report a NIC
  wait_for_guest_ip_timeout  = 30 # seconds to wait for an IP to be reported by VMware tools
  num_cpus                   = var.num-cpus
  memory                     = var.vm-memory # in MB
  boot_delay                 = 2000          # ms delay before boot; gives BIOS time to settle on clone

  # Stamp the VM annotation with the user-supplied notes and a deploy timestamp
  annotation = <<-EOT
    ${var.notes}.
    Deployed via Terraform ${formatdate("MMM DD YYYY hh:mm ZZZ", timestamp())}.
    EOT

  # Inherit guest OS type, SCSI controller type, and firmware (BIOS vs EFI) from the template
  #guest_id = "windows9Server64Guest"  # override example if template guest_id is wrong
  #firmware = "efi"                    # override example for explicit EFI boot
  guest_id  = data.vsphere_virtual_machine.template.guest_id
  scsi_type = data.vsphere_virtual_machine.template.scsi_type
  firmware  = data.vsphere_virtual_machine.template.firmware
  #hardware_version = 13  # pin VM hardware version if needed for older ESXi compatibility

  # Attach the VM NIC to the specified port group
  network_interface {
    network_id = data.vsphere_network.network.id
  }

  # Disk layout: two disks defined explicitly by size from the CSV
  # (The commented-out block below would inherit disk size from the template instead)
  /*
  disk {
    label            = "disk0"
    size             = data.vsphere_virtual_machine.template.disks.0.size
    thin_provisioned = data.vsphere_virtual_machine.template.disks.0.thin_provisioned
  }
  */

  # OS / C: drive — unit_number defaults to 0 (must match template disk position)
  disk {
    label            = "disk0"
    size             = var.drive_0_size
    thin_provisioned = var.vmdkthin_prov # true = thin, false = thick lazy-zeroed
    eagerly_scrub    = var.eager_scrub   # true = thick eager-zeroed; requires thin_provisioned = false
    #unit_number      = 1  # only needed if this disk is NOT the first SCSI device
  }

  # Data / D: drive — unit_number 1 places it as the second SCSI device
  disk {
    label            = "disk1"
    size             = var.drive_1_size
    thin_provisioned = var.vmdkthin_prov
    eagerly_scrub    = var.eager_scrub
    unit_number      = 1
  }

  # Virtual CD-ROM backed by the vSphere client device (no ISO needed)
  cdrom {
    client_device = true
  }

  # After initial creation, ignore all drift — Terraform owns create/destroy but not day-2 changes.
  # This prevents Terraform from reverting manual changes (e.g. CPU/memory hot-add after deployment).
  lifecycle {
    ignore_changes = all
  }

  # Clone the template and run Windows sysprep customization
  clone {
    template_uuid = data.vsphere_virtual_machine.template.id
    customize {
      timeout = 30 # minutes to wait for customization to complete before failing

      windows_options {
        computer_name         = var.vm-guest-name
        admin_password        = var.local-admin-pwd # local Administrator password set during sysprep
        domain_admin_user     = var.vm-user         # AD account used to join the domain
        domain_admin_password = var.vm-password

        join_domain       = var.ad-domain
        time_zone         = var.time_zone
        product_key       = var.product-key
        organization_name = var.organization
        auto_logon        = true # log on automatically after sysprep reboot to run the commands below

        # Win11-24H2 template needs 2 auto-logons: first finishes OOBE, second runs the commands
        # All other templates only need 1
        auto_logon_count = data.vsphere_virtual_machine.template.name == "Win11-24H2-Template.v3" ? 2 : 1

        # Commands run once on first login after domain join, in order:
        run_once_command_list = [
          # Reassign the CD-ROM drive letter to Y: to free up D: for the data disk
          "powershell.exe Get-WmiObject -Class Win32_volume -Filter 'DriveType = 5' | Set-WmiInstance -Arguments @{DriveLetter='Y:'}",
          # Initialize disk 1 (the second VMDK), partition as GPT, format NTFS, assign D:
          "powershell.exe -Command Get-Disk | Where-Object Number -eq \"1\" | Initialize-Disk -PartitionStyle GPT -PassThru | New-Volume -FileSystem NTFS -DriveLetter D -FriendlyName \"Data\"",
          # Disable IPv6 on all adapters (org standard — IPv4 only environment)
          "powershell.exe Get-NetAdapter | ForEach-Object {Set-NetAdapterBinding -Name $_.Name -ComponentID ms_tcpip6 -Enabled $False}",
          # Disable Windows Firewall on all profiles (managed by GPO instead)
          "powershell.exe Set-NetFirewallProfile -Profile Domain,Private,Public -Enabled False",
          # Log off so the auto-logon session is cleaned up; VM stays running
          "powershell.exe shutdown -l"
        ]
      }

      # Static IP assignment for this VM
      network_interface {
        ipv4_address    = var.ipv4-addr
        ipv4_netmask    = var.ipv4-mask
        dns_server_list = var.dns-list
      }
      ipv4_gateway = var.ipv4-gw
    }
  }
}

