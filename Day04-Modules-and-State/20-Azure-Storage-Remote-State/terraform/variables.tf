variable "subscription_id" {
  description = "Azure subscription ID for the student environment."
  type        = string
}

variable "resource_group_name" {
  description = "Pre-provisioned student resource group."
  type        = string
}

variable "storage_account_name" {
  description = "Pre-provisioned student storage account."
  type        = string
}

variable "container_name" {
  description = "Dedicated container used for the remote-state migration demonstration."
  type        = string
  default     = "tf004-m20-demo"

  validation {
    condition     = var.container_name == "tf004-m20-demo"
    error_message = "This module uses the dedicated tf004-m20-demo container."
  }
}
