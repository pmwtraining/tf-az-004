data "azurerm_resource_group" "student" {
  name = var.resource_group_name
}

data "azurerm_virtual_network" "training" {
  name                = var.virtual_network_name
  resource_group_name = data.azurerm_resource_group.student.name
}

data "azurerm_subnet" "app" {
  name                 = var.app_subnet_name
  virtual_network_name = data.azurerm_virtual_network.training.name
  resource_group_name  = data.azurerm_resource_group.student.name
}

resource "azurerm_network_security_group" "app" {
  name                = "nsg-app-${replace(var.resource_group_name, "rg-tf004-", "tf004-")}"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.student.name
  tags                = var.tags
}

resource "azurerm_network_security_rule" "allow_app_tcp" {
  name                        = "Allow-App-TCP-${var.app_port}"
  priority                    = 300
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = tostring(var.app_port)
  source_address_prefix       = "VirtualNetwork"
  destination_address_prefix  = "*"
  resource_group_name         = data.azurerm_resource_group.student.name
  network_security_group_name = azurerm_network_security_group.app.name
  description                 = "Allow application traffic from within the virtual network."
}

resource "azurerm_network_security_rule" "deny_ssh_from_internet" {
  name                        = "Deny-SSH-From-Internet"
  priority                    = 4000
  direction                   = "Inbound"
  access                      = "Deny"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = "Internet"
  destination_address_prefix  = "*"
  resource_group_name         = data.azurerm_resource_group.student.name
  network_security_group_name = azurerm_network_security_group.app.name
  description                 = "Explicit teaching rule to deny inbound SSH from the Internet."
}

resource "azurerm_subnet_network_security_group_association" "app" {
  subnet_id                 = data.azurerm_subnet.app.id
  network_security_group_id = azurerm_network_security_group.app.id
}
