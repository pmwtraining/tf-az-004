output "vm_name" {
  description = "Deployed Linux VM name."
  value       = azurerm_linux_virtual_machine.vm.name
}

output "vm_size" {
  description = "Deployed VM SKU."
  value       = azurerm_linux_virtual_machine.vm.size
}

output "location" {
  description = "VM region."
  value       = azurerm_linux_virtual_machine.vm.location
}

output "private_ip_address" {
  description = "Private IP assigned to the VM NIC."
  value       = azurerm_network_interface.vm.private_ip_address
}

output "nic_id" {
  description = "NIC managed by Module 14."
  value       = azurerm_network_interface.vm.id
}

output "subnet_id" {
  description = "Existing subnet connected to the NIC."
  value       = data.azurerm_subnet.app.id
}

output "public_ip_created" {
  description = "This module does not create a public IP."
  value       = false
}
