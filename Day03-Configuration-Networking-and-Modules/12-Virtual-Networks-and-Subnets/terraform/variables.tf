variable "subscription_id" {
  description = "ID of the active Terraform training subscription."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-fA-F-]{36}$", var.subscription_id))
    error_message = "subscription_id must be a valid Azure subscription GUID."
  }
}

variable "resource_group_name" {
  description = "Assigned student resource group. Do not use a shared resource group."
  type        = string

  validation {
    condition     = can(regex("^rg-tf004-student[0-9]{2}$", var.resource_group_name))
    error_message = "resource_group_name must match rg-tf004-studentNN."
  }
}

variable "location" {
  description = "Azure region used by the PMWI Terraform 004 networking modules."
  type        = string
  default     = "norwaywest"

  validation {
    condition     = var.location == "norwaywest"
    error_message = "This module must use the Norway West region: norwaywest."
  }
}

variable "vnet_address_space" {
  description = "IPv4 address space assigned to the training virtual network."
  type        = list(string)
  default     = ["10.40.0.0/16"]
}

variable "app_subnet_prefixes" {
  description = "CIDR prefixes for the application subnet."
  type        = list(string)
  default     = ["10.40.1.0/24"]
}

variable "data_subnet_prefixes" {
  description = "CIDR prefixes for the data subnet."
  type        = list(string)
  default     = ["10.40.2.0/24"]
}

variable "tags" {
  description = "Tags applied to the VNet."
  type        = map(string)
  default = {
    Course      = "Terraform-Associate-004"
    Module      = "12"
    ManagedBy   = "Terraform"
    Environment = "Training"
  }
}
