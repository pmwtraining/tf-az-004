variable "subscription_id" {
  description = "ID of the active Terraform training subscription."
  type        = string
  validation {
    condition     = can(regex("^[0-9a-fA-F-]{36}$", var.subscription_id))
    error_message = "subscription_id must be a valid Azure subscription GUID."
  }
}

variable "resource_group_name" {
  description = "Assigned student resource group."
  type        = string
  validation {
    condition     = can(regex("^rg-tf004-student[0-9]{2}$", var.resource_group_name))
    error_message = "resource_group_name must match rg-tf004-studentNN."
  }
}

variable "location" {
  description = "Azure region."
  type        = string
  default     = "norwaywest"
  validation {
    condition     = var.location == "norwaywest"
    error_message = "This module must use Norway West: norwaywest."
  }
}

variable "virtual_network_name" {
  description = "Existing VNet created by Module 12."
  type        = string
}

variable "app_subnet_name" {
  description = "Existing application subnet created by Module 12."
  type        = string
  default     = "snet-app"
}

variable "app_port" {
  description = "Application TCP port allowed from the virtual network."
  type        = number
  default     = 8080
  validation {
    condition     = var.app_port >= 1 && var.app_port <= 65535
    error_message = "app_port must be between 1 and 65535."
  }
}

variable "tags" {
  description = "Tags applied to the NSG."
  type        = map(string)
  default = {
    Course      = "Terraform-Associate-004"
    Module      = "13"
    ManagedBy   = "Terraform"
    Environment = "Training"
  }
}
