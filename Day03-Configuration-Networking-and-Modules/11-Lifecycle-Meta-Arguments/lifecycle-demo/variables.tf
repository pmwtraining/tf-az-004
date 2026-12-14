variable "deployment_revision" {
  description = "Change this value to demonstrate replace_triggered_by."
  type        = string
  default     = "revision-1"
}

variable "replacement_revision" {
  description = "Change this value to demonstrate create_before_destroy."
  type        = string
  default     = "revision-1"
}
