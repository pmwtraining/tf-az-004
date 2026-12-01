variable "subscription_id" {
  description = "Azure training subscription ID."
  type        = string
}

variable "resource_group_name" {
  description = "Existing student resource group; this lab does not create it."
  type        = string
}

variable "location" {
  description = "Azure region for the Linux virtual machine."
  type        = string
  default     = "uksouth"

  validation {
    condition     = var.location == "uksouth"
    error_message = "This training lab must use the UK South Azure region."
  }
}

variable "vm_name" {
  description = "Linux VM name."
  type        = string
  default     = "vm-tf004-linux"
  validation {
    condition     = can(regex("^[A-Za-z0-9-]{3,20}$", var.vm_name))
    error_message = "Use 3-20 letters, numbers or hyphens."
  }
}

variable "vm_size" {
  description = "Azure Linux virtual machine size."
  type        = string
  default     = "Standard_D2s_v5"
}

variable "admin_username" {
  description = "Linux administrator username."
  type        = string
  default     = "azureuser"
  validation {
    condition     = can(regex("^[a-z_][a-z0-9_-]{0,31}$", var.admin_username))
    error_message = "Use a valid lowercase Linux username."
  }
}

variable "admin_ssh_public_key" {
  description = "SSH public key only. Never provide a private key."
  type        = string
  sensitive   = true
}

variable "ssh_source_address_prefix" {
  description = "Workstation public IPv4 CIDR, preferably a single address with /32."
  type        = string
  validation {
    condition     = can(cidrhost(var.ssh_source_address_prefix, 0))
    error_message = "Provide a valid IPv4 CIDR such as 203.0.113.10/32."
  }
}
