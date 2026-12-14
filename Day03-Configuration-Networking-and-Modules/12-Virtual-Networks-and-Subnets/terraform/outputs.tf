output "virtual_network_name" {
  description = "Name of the training virtual network."
  value       = azurerm_virtual_network.training.name
}

output "virtual_network_id" {
  description = "Resource ID of the training virtual network."
  value       = azurerm_virtual_network.training.id
}

output "virtual_network_address_space" {
  description = "Address space assigned to the virtual network."
  value       = azurerm_virtual_network.training.address_space
}

output "app_subnet_id" {
  description = "Resource ID of the application subnet."
  value       = azurerm_subnet.app.id
}

output "data_subnet_id" {
  description = "Resource ID of the data subnet."
  value       = azurerm_subnet.data.id
}

output "resource_group_name" {
  description = "Assigned student resource group."
  value       = data.azurerm_resource_group.student.name
}

output "location" {
  description = "Azure region used by the module."
  value       = azurerm_virtual_network.training.location
}
