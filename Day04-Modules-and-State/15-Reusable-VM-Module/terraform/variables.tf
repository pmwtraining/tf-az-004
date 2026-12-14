variable "subscription_id" {
  description = "Azure classroom subscription ID."
  type        = string
}
variable "resource_group_name" {
  description = "Assigned student resource group."
  type        = string
}
variable "location" {
  description = "Azure deployment region."
  type        = string
  default     = "norwaywest"
}
variable "vnet_name" {
  description = "Existing student virtual network."
  type        = string
}
variable "subnet_name" {
  description = "Existing student application subnet."
  type        = string
  default     = "snet-app"
}
variable "network_security_group_name" {
  description = "Existing student application NSG from Module 13."
  type        = string
}
variable "delegate_source_ip" {
  description = "Delegate workstation public IPv4 address in CIDR notation, normally x.x.x.x/32."
  type        = string
  validation {
    condition = (
      var.delegate_source_ip == "0.0.0.0/0" ||
      can(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}/32$", var.delegate_source_ip))
    )
    error_message = "Use a delegate workstation public IPv4 address with /32, or 0.0.0.0/0 for the designated training exercise."
  }
}
variable "vm_name" {
  description = "Name of the virtual machine."
  type        = string
  default     = "vm-tf004-module15"
}
variable "vm_size" {
  description = "Azure VM SKU."
  type        = string
  default     = "Standard_D2s_v5"
}
variable "admin_username" {
  description = "Linux administrator account."
  type        = string
  default     = "azureuser"
}
variable "ssh_public_key" {
  description = "Contents of the SSH public key."
  type        = string
  sensitive   = true
}
