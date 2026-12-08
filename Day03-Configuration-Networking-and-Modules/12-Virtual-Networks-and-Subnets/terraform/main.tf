data "azurerm_resource_group" "student" {
  name = var.resource_group_name
}

resource "azurerm_virtual_network" "training" {
  name                = "vnet-tf004-${replace(var.resource_group_name, "rg-tf004-", "")}"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.student.name
  address_space       = var.vnet_address_space
  tags                = var.tags
}

resource "azurerm_subnet" "app" {
  name                 = "snet-app"
  resource_group_name  = data.azurerm_resource_group.student.name
  virtual_network_name = azurerm_virtual_network.training.name
  address_prefixes     = var.app_subnet_prefixes
}

resource "azurerm_subnet" "data" {
  name                 = "snet-data"
  resource_group_name  = data.azurerm_resource_group.student.name
  virtual_network_name = azurerm_virtual_network.training.name
  address_prefixes     = var.data_subnet_prefixes
}
