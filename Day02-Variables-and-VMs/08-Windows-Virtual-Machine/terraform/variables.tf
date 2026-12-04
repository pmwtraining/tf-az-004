variable "subscription_id" {
  description = "ID of the training subscription named Terraform."
  type        = string
}

variable "resource_group_name" {
  description = "Existing assigned student resource group. This lab does not create or delete it."
  type        = string

  validation {
    condition     = can(regex("^rg-tf004-student([0][1-9]|1[0-2])$", var.resource_group_name))
    error_message = "Use your assigned resource group: rg-tf004-student01 through rg-tf004-student12."
  }
}

variable "location" {
  description = "Azure region used by this course lab."
  type        = string
  default     = "uksouth"

  validation {
    condition     = var.location == "uksouth"
    error_message = "This lab is standardized on UK South (uksouth)."
  }
}

variable "workstation_ip_cidr" {
  description = "Your current public IPv4 address in CIDR notation, normally /32, allowed to connect over RDP."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.workstation_ip_cidr)) && can(regex("^[0-9.]+/32$", var.workstation_ip_cidr))
    error_message = "Enter your public IPv4 address with a /32 suffix."
  }
}

variable "admin_username" {
  description = "Local Windows administrator account name."
  type        = string
  default     = "azureadmin"

  validation {
    condition     = length(var.admin_username) >= 3 && length(var.admin_username) <= 20 && !can(regex("[\\\\/\\[\\]:|<>+=;,?*@]", var.admin_username))
    error_message = "Use a valid Windows VM administrator name between 3 and 20 characters."
  }
}

variable "admin_password" {
  description = "Windows administrator password. Supply through TF_VAR_admin_password; never commit it."
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.admin_password) >= 12 && length(var.admin_password) <= 123 && can(regex("[A-Z]", var.admin_password)) && can(regex("[a-z]", var.admin_password)) && can(regex("[0-9]", var.admin_password)) && can(regex("[^A-Za-z0-9]", var.admin_password))
    error_message = "Password must be 12–123 characters and include uppercase, lowercase, numeric and special characters."
  }
}

variable "vm_size" {
  description = "Azure VM size. Change only with instructor approval after checking quota and availability."
  type        = string
  default     = "Standard_D2s_v5"
}
