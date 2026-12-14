data "azurerm_resource_group" "student" {
  name = var.student_resource_group_name
}

resource "azurerm_virtual_network" "training" {
  name                = "vnet-tf004-m11"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.student.name
  address_space       = ["10.111.0.0/16"]

  tags = {
    Course = "Terraform-Associate-004"
    Module = "11"
  }
}

resource "azurerm_subnet" "training" {
  name                 = "snet-tf004-m11"
  resource_group_name  = data.azurerm_resource_group.student.name
  virtual_network_name = azurerm_virtual_network.training.name
  address_prefixes     = ["10.111.1.0/24"]
}

resource "azurerm_network_security_group" "training" {
  name                = "nsg-tf004-m11"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.student.name

  tags = {
    Course      = "Terraform-Associate-004"
    Module      = "11"
    Owner       = "PMWI"
    ManagedBy   = "Terraform"
    Environment = "Training"
  }

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Owner"]]
  }
}

resource "azurerm_subnet_network_security_group_association" "training" {
  subnet_id                 = azurerm_subnet.training.id
  network_security_group_id = azurerm_network_security_group.training.id
}

output "virtual_network_id" {
  description = "ID of the training virtual network."
  value       = azurerm_virtual_network.training.id
}

output "subnet_id" {
  description = "ID of the training subnet."
  value       = azurerm_subnet.training.id
}

output "network_security_group_id" {
  description = "ID of the training network security group."
  value       = azurerm_network_security_group.training.id
}
