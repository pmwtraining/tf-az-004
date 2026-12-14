variable "subscription_id" {
  description = "Azure training subscription ID."
  type        = string
}

variable "resource_group_name" {
  description = "Existing student resource group. This lab does not create or delete it."
  type        = string
}

variable "location" {
  description = "Azure region used by the Module 07 and Module 08 VM labs."
  type        = string
  default     = "uksouth"

  validation {
    condition     = var.location == "uksouth"
    error_message = "This training lab must use the UK South Azure region."
  }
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
    condition     = can(cidrhost(var.ssh_source_address_prefix, 0)) && can(regex("^[0-9.]+/[0-9]{1,2}$", var.ssh_source_address_prefix))
    error_message = "Provide a valid IPv4 CIDR such as 203.0.113.10/32."
  }
}

variable "vms" {
  description = "VM definitions keyed by stable logical names. Each entry controls its Azure name and size."
  type = map(object({
    name = string
    size = string
  }))

  default = {
    web = {
      name = "vm-tf004-web"
      size = "Standard_D2s_v5"
    }
    app = {
      name = "vm-tf004-app"
      size = "Standard_D2s_v5"
    }
    database = {
      name = "vm-tf004-db"
      size = "Standard_D2s_v5"
    }
  }

  validation {
    condition = (
      length(var.vms) == 3 &&
      contains(keys(var.vms), "web") &&
      contains(keys(var.vms), "app") &&
      contains(keys(var.vms), "database")
    )
    error_message = "Define exactly three VM keys: web, app, and database."
  }

  validation {
    condition = alltrue([
      for vm in values(var.vms) :
      can(regex("^[A-Za-z0-9-]{3,20}$", vm.name)) && length(vm.size) > 0
    ])
    error_message = "Each VM name must use 3-20 letters, numbers or hyphens, and each size must be non-empty."
  }
}
