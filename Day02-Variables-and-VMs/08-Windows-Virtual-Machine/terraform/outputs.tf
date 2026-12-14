output "vm_name" {
  description = "Name of the Windows virtual machine."
  value       = azurerm_windows_virtual_machine.lab.name
}

output "public_ip_address" {
  description = "Public IP address for the Windows VM."
  value       = azurerm_public_ip.lab.ip_address
}

output "private_ip_address" {
  description = "Private IP address assigned to the Windows VM NIC."
  value       = azurerm_network_interface.lab.private_ip_address
}

output "rdp_destination" {
  description = "RDP destination. Connect only from the workstation CIDR allowed by the NSG."
  value       = "${azurerm_public_ip.lab.ip_address}:3389"
}
