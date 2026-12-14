output "storage_account_name" {
  description = "Name of the deployed Storage Account."
  value       = azurerm_storage_account.lab04.name
}

output "storage_account_id" {
  description = "Azure resource ID of the Storage Account."
  value       = azurerm_storage_account.lab04.id
}

output "storage_account_location" {
  description = "Azure region of the Storage Account."
  value       = azurerm_storage_account.lab04.location
}

output "storage_account_replication" {
  description = "Storage Account replication configuration."
  value       = azurerm_storage_account.lab04.account_replication_type
}
