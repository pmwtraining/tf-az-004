output "resource_group_name" {
  description = "Existing student resource group."
  value       = data.azurerm_resource_group.student.name
}

output "virtual_network_name" {
  description = "Module 10 virtual network."
  value       = azurerm_virtual_network.lab.name
}

output "subnet_id" {
  description = "Module 10 subnet resource ID."
  value       = azurerm_subnet.lab.id
}

output "network_security_group_name" {
  description = "Module 10 network security group."
  value       = azurerm_network_security_group.lab.name
}

output "network_interface_name" {
  description = "Module 10 network interface."
  value       = azurerm_network_interface.lab.name
}

output "network_interface_private_ip" {
  description = "Private IP address allocated to the network interface."
  value       = azurerm_network_interface.lab.private_ip_address
}
