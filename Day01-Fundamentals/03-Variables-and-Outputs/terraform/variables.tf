variable "resource_group_name" {
  description = "Name of the assigned student resource group."
  type        = string

  validation {
    condition     = can(regex("^rg-tf004-student[0-9]{2}$", var.resource_group_name))
    error_message = "Use your assigned resource group, for example rg-tf004-student01."
  }
}

variable "expected_location" {
  description = "Expected Azure region for the student resource group."
  type        = string
  default     = "norwayeast"
}

variable "environment" {
  description = "Environment classification."
  type        = string
  default     = "training"

  validation {
    condition     = contains(["development", "test", "production", "training"], lower(var.environment))
    error_message = "Environment must be development, test, production or training."
  }
}

variable "student_number" {
  description = "Student identifier used for output demonstration."
  type        = number

  validation {
    condition     = var.student_number >= 1 && var.student_number <= 12
    error_message = "Student number must be between 1 and 12."
  }
}
