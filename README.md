<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 0.13 |
| <a name="requirement_vsphere"></a> [vsphere](#requirement\_vsphere) | ~>2.15.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_vsphere"></a> [vsphere](#provider\_vsphere) | ~>2.15.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [vsphere_virtual_machine.windows_vm](https://registry.terraform.io/providers/vmware/vsphere/latest/docs/resources/virtual_machine) | resource |
| [vsphere_compute_cluster.cluster](https://registry.terraform.io/providers/vmware/vsphere/latest/docs/data-sources/compute_cluster) | data source |
| [vsphere_datacenter.datacenter](https://registry.terraform.io/providers/vmware/vsphere/latest/docs/data-sources/datacenter) | data source |
| [vsphere_datastore.datastore](https://registry.terraform.io/providers/vmware/vsphere/latest/docs/data-sources/datastore) | data source |
| [vsphere_network.network](https://registry.terraform.io/providers/vmware/vsphere/latest/docs/data-sources/network) | data source |
| [vsphere_virtual_machine.template](https://registry.terraform.io/providers/vmware/vsphere/latest/docs/data-sources/virtual_machine) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_ad-domain"></a> [ad-domain](#input\_ad-domain) | Active Directory domain the VM will join during sysprep customization | `string` | n/a | yes |
| <a name="input_data-center"></a> [data-center](#input\_data-center) | Name of the vSphere datacenter object (e.g. DataCenter\_VC03) | `string` | n/a | yes |
| <a name="input_data-store"></a> [data-store](#input\_data-store) | Name of the vSphere datastore where VM files will be stored | `string` | n/a | yes |
| <a name="input_dns-list"></a> [dns-list](#input\_dns-list) | Ordered list of DNS server IPs assigned during sysprep (e.g. ["8.8.8.8", "4.4.4.4"]) | `list(string)` | <pre>[<br/>  "8.8.8.8",<br/>  "4.4.4.4"<br/>]</pre> | no |
| <a name="input_drive_0_size"></a> [drive\_0\_size](#input\_drive\_0\_size) | Size of the OS disk (disk0 / C:) in GB | `number` | `150` | no |
| <a name="input_drive_1_size"></a> [drive\_1\_size](#input\_drive\_1\_size) | Size of the data disk (disk1 / D:) in GB; initialized and formatted by run\_once\_command\_list | `number` | `50` | no |
| <a name="input_eager_scrub"></a> [eager\_scrub](#input\_eager\_scrub) | true = thick eager-zeroed (pre-zero disk); requires vmdkthin\_prov = false. Best for performance-sensitive workloads. | `bool` | `false` | no |
| <a name="input_ipv4-addr"></a> [ipv4-addr](#input\_ipv4-addr) | Static IPv4 address assigned to the VM NIC | `string` | n/a | yes |
| <a name="input_ipv4-gw"></a> [ipv4-gw](#input\_ipv4-gw) | Default IPv4 gateway for the VM | `string` | n/a | yes |
| <a name="input_ipv4-mask"></a> [ipv4-mask](#input\_ipv4-mask) | IPv4 subnet mask in prefix-length notation (e.g. 23 for /23) | `number` | n/a | yes |
| <a name="input_local-admin-pwd"></a> [local-admin-pwd](#input\_local-admin-pwd) | Local Administrator password set on the VM during sysprep | `string` | n/a | yes |
| <a name="input_notes"></a> [notes](#input\_notes) | Free-text annotation stored on the VM in vSphere (e.g. owner name / ticket number) | `string` | `"My annotation"` | no |
| <a name="input_num-cpus"></a> [num-cpus](#input\_num-cpus) | Number of vCPUs to allocate to the VM | `number` | `2` | no |
| <a name="input_organization"></a> [organization](#input\_organization) | Populates the organization field in the general Windows system information | `string` | n/a | yes |
| <a name="input_product-key"></a> [product-key](#input\_product-key) | Windows product key applied during sysprep (KMS / MAK key) | `string` | n/a | yes |
| <a name="input_time_zone"></a> [time\_zone](#input\_time\_zone) | The time zone for the virtual machine | `number` | `35` | no |
| <a name="input_vm-guest-name"></a> [vm-guest-name](#input\_vm-guest-name) | VM display name in vSphere and the Windows computer name set during sysprep | `string` | n/a | yes |
| <a name="input_vm-memory"></a> [vm-memory](#input\_vm-memory) | RAM allocated to the VM in MB (e.g. 16384 = 16 GB) | `number` | `16384` | no |
| <a name="input_vm-network"></a> [vm-network](#input\_vm-network) | Name of the vSphere port group / network to attach the VM NIC to | `string` | n/a | yes |
| <a name="input_vm-password"></a> [vm-password](#input\_vm-password) | Password for vm-user | `string` | n/a | yes |
| <a name="input_vm-template"></a> [vm-template](#input\_vm-template) | Name of the vSphere VM template to clone (e.g. Win11-24H2-Template) | `string` | n/a | yes |
| <a name="input_vm-user"></a> [vm-user](#input\_vm-user) | AD account used to authenticate to vSphere and join VMs to the domain | `string` | n/a | yes |
| <a name="input_vmcluster-name"></a> [vmcluster-name](#input\_vmcluster-name) | Name of the vSphere compute cluster (e.g. Cluster-3) | `string` | n/a | yes |
| <a name="input_vmdkthin_prov"></a> [vmdkthin\_prov](#input\_vmdkthin\_prov) | true = thin-provisioned disks (allocate on write); false = thick lazy-zeroed | `bool` | `true` | no |

## Outputs

No outputs.
<!-- END_TF_DOCS -->