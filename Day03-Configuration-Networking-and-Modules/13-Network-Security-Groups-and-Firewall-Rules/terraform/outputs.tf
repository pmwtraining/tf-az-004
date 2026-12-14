output "network_security_group_name" {
  description = "Name of the application NSG."
  value       = azurerm_network_security_group.app.name
}

output "network_security_group_id" {
  description = "Resource ID of the application NSG."
  value       = azurerm_network_security_group.app.id
}

output "virtual_network_name" {
  description = "Existing VNet discovered by this module."
  value       = data.azurerm_virtual_network.training.name
}

output "app_subnet_name" {
  description = "Existing application subnet associated with the NSG."
  value       = data.azurerm_subnet.app.name
}

output "app_subnet_id" {
  description = "Resource ID of the application subnet."
  value       = data.azurerm_subnet.app.id
}

output "app_port" {
  description = "Allowed application TCP port."
  value       = var.app_port
}
