data "azurerm_resource_group" "student" {
  name = var.resource_group_name
}

data "azurerm_client_config" "current" {}

output "resource_group_name" {
  description = "Name of the assigned resource group."
  value       = data.azurerm_resource_group.student.name
}

output "resource_group_location" {
  description = "Azure region containing the resource group."
  value       = data.azurerm_resource_group.student.location
}

output "location_matches_expected" {
  description = "Whether the resource group is in the expected region."
  value       = lower(data.azurerm_resource_group.student.location) == lower(var.expected_location)
}

output "environment" {
  description = "Environment classification supplied through an input variable."
  value       = var.environment
}

output "student_number" {
  description = "Student number supplied through an input variable."
  value       = var.student_number
}

output "subscription_id" {
  description = "Azure subscription used by the authenticated session."
  value       = data.azurerm_client_config.current.subscription_id
}
