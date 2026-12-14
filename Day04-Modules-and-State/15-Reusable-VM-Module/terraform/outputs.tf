output "vm_name" {
  description = "Virtual machine name."
  value       = module.linux_vm.vm_name
}
output "private_ip_address" {
  description = "Private IP assigned to the VM NIC."
  value       = module.linux_vm.private_ip_address
}
output "public_ip_address" {
  description = "Public IP for restricted SSH access from the delegate workstation."
  value       = module.linux_vm.public_ip_address
}
output "network_interface_id" {
  description = "Network interface resource ID."
  value       = module.linux_vm.network_interface_id
}
output "subnet_id" {
  description = "Subnet used by the VM."
  value       = data.azurerm_subnet.student.id
}