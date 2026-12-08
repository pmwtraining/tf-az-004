variable "subscription_id" {
  description = "Azure subscription ID for the training subscription."
  type        = string
}

variable "resource_group_name" {
  description = "Pre-provisioned student resource group."
  type        = string
}

variable "vnet_name" {
  description = "Existing VNet created by Module 12."
  type        = string
}

variable "subnet_name" {
  description = "Existing application subnet."
  type        = string
  default     = "snet-app"
}

variable "vm_name" {
  description = "Linux VM name."
  type        = string
}

variable "nic_name" {
  description = "VM network interface name."
  type        = string
}

variable "location" {
  description = "Azure region used for Day 03."
  type        = string
  default     = "norwaywest"
}

variable "vm_size" {
  description = "Standard DSv5 VM SKU."
  type        = string
  default     = "Standard_D2s_v5"
}

variable "admin_username" {
  description = "Linux administrator username."
  type        = string
  default     = "azureuser"
}

variable "admin_ssh_public_key" {
  description = "SSH public key only; never supply a private key."
  type        = string
  sensitive   = true
}
