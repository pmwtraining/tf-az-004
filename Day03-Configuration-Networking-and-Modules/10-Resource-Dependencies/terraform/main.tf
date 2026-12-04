data "azurerm_resource_group" "student" {
  name = var.resource_group_name
}

resource "azurerm_virtual_network" "lab" {
  name                = "${var.name_prefix}-vnet"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.student.name
  address_space       = [var.vnet_address_space]

  tags = {
    Course = "TF-004"
    Lab    = "10-Resource-Dependencies"
  }
}

resource "azurerm_subnet" "lab" {
  name                 = "${var.name_prefix}-subnet"
  resource_group_name  = data.azurerm_resource_group.student.name
  virtual_network_name = azurerm_virtual_network.lab.name
  address_prefixes     = [var.subnet_address_prefix]
}

resource "azurerm_network_security_group" "lab" {
  name                = "${var.name_prefix}-nsg"
  location            = data.azurerm_resource_group.student.location
  resource_group_name = data.azurerm_resource_group.student.name

  security_rule {
    name                       = "AllowVnetInbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "VirtualNetwork"
  }

  tags = {
    Course = "TF-004"
    Lab    = "10-Resource-Dependencies"
  }
}

resource "azurerm_subnet_network_security_group_association" "lab" {
  subnet_id                 = azurerm_subnet.lab.id
  network_security_group_id = azurerm_network_security_group.lab.id
}

resource "azurerm_network_interface" "lab" {
  name                = "${var.name_prefix}-nic"
  location            = data.azurerm_resource_group.student.location
  resource_group_name = data.azurerm_resource_group.student.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.lab.id
    private_ip_address_allocation = "Dynamic"
  }

  # The subnet_id reference creates an implicit dependency on the subnet.
  # This explicit dependency waits for the subnet/NSG association as well.
  depends_on = [
    azurerm_subnet_network_security_group_association.lab
  ]

  tags = {
    Course = "TF-004"
    Lab    = "10-Resource-Dependencies"
  }
}
