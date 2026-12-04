output "resource_group_name" {
  description = "Existing student resource group used by this lab."
  value       = data.azurerm_resource_group.student.name
}

output "linux_vm_names" {
  description = "Linux VM names keyed by web, app, and database."
  value       = { for key, vm in azurerm_linux_virtual_machine.vm : key => vm.name }
}

output "linux_vm_public_ips" {
  description = "Public IPv4 addresses keyed by VM role."
  value       = { for key, ip in azurerm_public_ip.vm : key => ip.ip_address }
}

output "linux_vm_private_ips" {
  description = "Private IPv4 addresses keyed by VM role."
  value       = { for key, nic in azurerm_network_interface.vm : key => nic.private_ip_address }
}

output "ssh_commands" {
  description = "SSH commands keyed by VM role. Ingress is restricted to the configured source CIDR."
  value = {
    for key, ip in azurerm_public_ip.vm :
    key => "ssh ${var.admin_username}@${ip.ip_address}"
  }
}
