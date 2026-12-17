output "demo_container_name" {
  description = "Name of the dedicated Module 20 demonstration container."
  value       = azurerm_storage_container.demo.name
}

output "demo_container_id" {
  description = "Resource ID of the demonstration container."
  value       = azurerm_storage_container.demo.id
}

output "storage_account_name" {
  description = "Existing student storage account used by this demonstration."
  value       = data.azurerm_storage_account.student.name
}
