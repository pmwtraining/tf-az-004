variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "development"
}

variable "vm_count" {
  description = "Number of virtual machines"
  type        = number
  default     = 2
}

variable "enable_monitoring" {
  description = "Whether monitoring is enabled"
  type        = bool
  default     = true
}

variable "vm_sizes" {
  description = "Example list of VM sizes"
  type        = list(string)
  default     = ["Standard_B1s", "Standard_B2s"]
}

variable "resource_tags" {
  description = "Example map of resource tags"
  type        = map(string)
  default = {
    Environment = "Development"
    Course      = "Terraform-004"
  }
}

variable "vm_configuration" {
  description = "Example strongly typed VM configuration"
  type = object({
    name       = string
    size       = string
    monitoring = bool
  })
  default = {
    name       = "tf004-vm01"
    size       = "Standard_B1s"
    monitoring = true
  }
}
