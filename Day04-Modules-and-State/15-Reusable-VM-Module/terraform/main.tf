data "azurerm_resource_group" "student" {
  name = var.resource_group_name
}
data "azurerm_virtual_network" "student" {
  name                = var.vnet_name
  resource_group_name = data.azurerm_resource_group.student.name
}
data "azurerm_subnet" "student" {
  name                 = var.subnet_name
  virtual_network_name = data.azurerm_virtual_network.student.name
  resource_group_name  = data.azurerm_resource_group.student.name
}

module "linux_vm" {
  source = "./modules/linux-vm"

  resource_group_name         = data.azurerm_resource_group.student.name
  location                    = var.location
  vm_name                     = var.vm_name
  vm_size                     = var.vm_size
  admin_username              = var.admin_username
  ssh_public_key              = var.ssh_public_key
  subnet_id                   = data.azurerm_subnet.student.id
  network_security_group_name = var.network_security_group_name
  delegate_source_ip          = var.delegate_source_ip

  tags = {
    Course  = "Terraform-Associate-004"
    Module  = "15"
    Student = var.resource_group_name
  }
}