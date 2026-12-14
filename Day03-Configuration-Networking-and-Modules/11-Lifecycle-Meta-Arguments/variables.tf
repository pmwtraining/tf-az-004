variable "subscription_id" {
  description = "Azure subscription ID used by the authenticated student."
  type        = string
  sensitive   = true
}

variable "student_resource_group_name" {
  description = "Pre-provisioned student resource group. This module never creates or deletes it."
  type        = string
}

variable "location" {
  description = "Azure region used by the course infrastructure examples."
  type        = string
  default     = "norwayeast"
}

variable "deployment_revision" {
  description = "Revision identifier used by the replace_triggered_by demonstration."
  type        = string
  default     = "revision-1"
}

variable "replacement_revision" {
  description = "Revision used to demonstrate create_before_destroy with terraform_data."
  type        = string
  default     = "revision-1"
}
