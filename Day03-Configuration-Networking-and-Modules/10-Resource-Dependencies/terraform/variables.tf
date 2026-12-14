variable "subscription_id" {
  description = "Azure subscription ID used for this student lab."
  type        = string
  sensitive   = true
}

variable "resource_group_name" {
  description = "Existing student resource group; this lab does not create or delete it."
  type        = string
  default     = "rg-tf004-student01"
}

variable "location" {
  description = "Azure region for Module 10."
  type        = string
  default     = "uksouth"
  validation {
    condition     = var.location == "uksouth"
    error_message = "Module 10 is designed for uksouth."
  }
}

variable "name_prefix" {
  description = "Prefix for Module 10 network resources."
  type        = string
  default     = "tf004-m10"
  validation {
    condition     = can(regex("^[a-z0-9-]{3,18}$", var.name_prefix))
    error_message = "Use 3-18 lowercase letters, digits, or hyphens."
  }
}

variable "vnet_address_space" {
  description = "Virtual network address space."
  type        = string
  default     = "10.100.0.0/16"
}

variable "subnet_address_prefix" {
  description = "Subnet address prefix."
  type        = string
  default     = "10.100.1.0/24"
}
