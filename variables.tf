variable "vm-user" {
  type        = string
  description = "AD account used to authenticate to vSphere and join VMs to the domain"
  sensitive   = true
}

variable "vm-password" {
  type        = string
  description = "Password for vm-user"
  sensitive   = true
}

variable "ad-domain" {
  type        = string
  description = "Active Directory domain the VM will join during sysprep customization"
}

variable "vmcluster-name" {
  type        = string
  description = "Name of the vSphere compute cluster (e.g. Cluster-3)"
}

variable "data-center" {
  type        = string
  description = "Name of the vSphere datacenter object (e.g. DataCenter_VC03)"
}

variable "data-store" {
  type        = string
  description = "Name of the vSphere datastore where VM files will be stored"
}

variable "vm-network" {
  type        = string
  description = "Name of the vSphere port group / network to attach the VM NIC to"
}

variable "vm-template" {
  type        = string
  description = "Name of the vSphere VM template to clone (e.g. Win11-24H2-Template)"
}

variable "vm-guest-name" {
  type        = string
  description = "VM display name in vSphere and the Windows computer name set during sysprep"
}

variable "local-admin-pwd" {
  type        = string
  description = "Local Administrator password set on the VM during sysprep"
  sensitive   = true
}

variable "ipv4-addr" {
  type        = string
  description = "Static IPv4 address assigned to the VM NIC"
}

variable "ipv4-mask" {
  type        = number
  description = "IPv4 subnet mask in prefix-length notation (e.g. 23 for /23)"
}

variable "ipv4-gw" {
  type        = string
  description = "Default IPv4 gateway for the VM"
}

variable "dns-list" {
  type        = list(string)
  description = "Ordered list of DNS server IPs assigned during sysprep (e.g. [\"8.8.8.8\", \"4.4.4.4\"])"
  default     = ["8.8.8.8", "4.4.4.4"]
}

variable "num-cpus" {
  type        = number
  description = "Number of vCPUs to allocate to the VM"
  default     = 2
}

variable "vm-memory" {
  type        = number
  description = "RAM allocated to the VM in MB (e.g. 16384 = 16 GB)"
  default     = 16384
}

variable "vmdkthin_prov" {
  type        = bool
  description = "true = thin-provisioned disks (allocate on write); false = thick lazy-zeroed"
  default     = true
}

variable "eager_scrub" {
  type        = bool
  description = "true = thick eager-zeroed (pre-zero disk); requires vmdkthin_prov = false. Best for performance-sensitive workloads."
  default     = false
}

variable "product-key" {
  type        = string
  description = "Windows product key applied during sysprep (KMS / MAK key)"
  sensitive   = true
}

variable "organization" {
  type        = string
  description = "Populates the organization field in the general Windows system information"
}

variable "time_zone" {
  type        = number
  description = "The time zone for the virtual machine"
  default     = 035 # 035 = Eastern Standard Time (Microsoft Time Zone Index Values)
}

variable "drive_0_size" {
  type        = number
  description = "Size of the OS disk (disk0 / C:) in GB"
  default     = 150
}

variable "drive_1_size" {
  type        = number
  description = "Size of the data disk (disk1 / D:) in GB; initialized and formatted by run_once_command_list"
  default     = 50
}

variable "notes" {
  type        = string
  description = "Free-text annotation stored on the VM in vSphere (e.g. owner name / ticket number)"
  default     = "My annotation"
}