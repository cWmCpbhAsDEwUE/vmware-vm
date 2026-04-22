terraform {
  required_version = ">= 0.13"
  required_providers {
    vsphere = {
      source  = "vmware/vsphere"
      version = "~>2.15.0" #  	Allows only the right-most version component to increment
    }
  }
}
