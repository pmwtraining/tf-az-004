data "azurerm_resource_group" "student" {
  name = var.resource_group_name
}

resource "azurerm_virtual_network" "lab" {
  name                = "vnet-tf004-windows"
  address_space       = ["10.80.0.0/16"]
  location            = var.location
  resource_group_name = data.azurerm_resource_group.student.name
  tags = {
    Course = "TF-004"
    Lab    = "08-Windows-Virtual-Machine"
  }
}

resource "azurerm_subnet" "lab" {
  name                 = "snet-tf004-windows"
  resource_group_name  = data.azurerm_resource_group.student.name
  virtual_network_name = azurerm_virtual_network.lab.name
  address_prefixes     = ["10.80.1.0/24"]
}

resource "azurerm_network_security_group" "lab" {
  name                = "nsg-tf004-windows"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.student.name

  security_rule {
    name                       = "Allow-RDP-From-Student-Workstation"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3389"
    source_address_prefix      = var.workstation_ip_cidr
    destination_address_prefix = "*"
  }

  tags = {
    Course = "TF-004"
    Lab    = "08-Windows-Virtual-Machine"
  }
}

resource "azurerm_public_ip" "lab" {
  name                = "pip-tf004-windows"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.student.name
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = {
    Course = "TF-004"
    Lab    = "08-Windows-Virtual-Machine"
  }
}

resource "azurerm_network_interface" "lab" {
  name                = "nic-tf004-windows"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.student.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.lab.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.lab.id
  }

  tags = {
    Course = "TF-004"
    Lab    = "08-Windows-Virtual-Machine"
  }
}

resource "azurerm_network_interface_security_group_association" "lab" {
  network_interface_id      = azurerm_network_interface.lab.id
  network_security_group_id = azurerm_network_security_group.lab.id
}

resource "azurerm_windows_virtual_machine" "lab" {
  name                = "vm-tf004-windows"
  computer_name       = "tf004win"
  resource_group_name = data.azurerm_resource_group.student.name
  location            = var.location
  size                = var.vm_size
  admin_username      = var.admin_username
  admin_password      = var.admin_password

  network_interface_ids = [
    azurerm_network_interface.lab.id
  ]

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2022-datacenter-azure-edition"
    version   = "latest"
  }

  os_disk {
    name                 = "osdisk-tf004-windows"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  boot_diagnostics {}

  tags = {
    Course = "TF-004"
    Lab    = "08-Windows-Virtual-Machine"
  }
}
