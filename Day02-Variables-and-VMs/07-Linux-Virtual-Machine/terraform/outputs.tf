output "resource_group_name" {
  description = "Existing student resource group used by this lab."
  value       = data.azurerm_resource_group.student.name
}

output "linux_vm_name" {
  description = "Linux VM name."
  value       = azurerm_linux_virtual_machine.linux.name
}

output "linux_vm_public_ip" {
  description = "VM public IPv4 address."
  value       = azurerm_public_ip.linux.ip_address
}

output "linux_vm_private_ip" {
  description = "VM private IPv4 address."
  value       = azurerm_network_interface.linux.private_ip_address
}

output "ssh_command" {
  description = "SSH command; ingress is restricted to the configured source CIDR."
  value       = "ssh ${var.admin_username}@${azurerm_public_ip.linux.ip_address}"
}
