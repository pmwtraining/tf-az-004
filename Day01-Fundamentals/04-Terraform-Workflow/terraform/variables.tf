variable "subscription_id" {
  description = "Azure subscription ID for this student deployment."
  type        = string
}

variable "resource_group_name" {
  description = "Assigned student resource group."
  type        = string

  validation {
    condition     = can(regex("^rg-tf004-student[0-9]{2}$", var.resource_group_name))
    error_message = "Use your assigned Terraform 004 student resource group."
  }
}

variable "location" {
  description = "Expected Azure deployment region."
  type        = string
  default     = "norwayeast"

  validation {
    condition     = lower(var.location) == "norwayeast"
    error_message = "This lab must use norwayeast."
  }
}

variable "storage_account_name" {
  description = "Globally unique Azure Storage Account name."
  type        = string

  validation {
    condition     = can(regex("^sttf004student[0-9]{2}[a-z0-9]{3,8}$", var.storage_account_name)) && length(var.storage_account_name) <= 24
    error_message = "Use sttf004studentNN followed by 3-8 lowercase letters or numbers. Maximum length is 24."
  }
}
