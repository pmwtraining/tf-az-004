output "environment" {
  description = "Selected environment"
  value       = var.environment
}

output "vm_count" {
  description = "Requested VM count"
  value       = var.vm_count
}

output "monitoring_enabled" {
  description = "Monitoring setting"
  value       = var.enable_monitoring
}

output "vm_sizes" {
  description = "Configured VM sizes"
  value       = var.vm_sizes
}

output "resource_tags" {
  description = "Configured resource tags"
  value       = var.resource_tags
}

output "vm_configuration" {
  description = "Configured VM object"
  value       = var.vm_configuration
}
