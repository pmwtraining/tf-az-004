data "azurerm_resource_group" "student" {
  name = var.resource_group_name
}

resource "azurerm_virtual_network" "linux" {
  name                = "${var.vm_name}-vnet"
  address_space       = ["10.70.0.0/16"]
  location            = var.location
  resource_group_name = data.azurerm_resource_group.student.name
}

resource "azurerm_subnet" "linux" {
  name                 = "${var.vm_name}-subnet"
  resource_group_name  = data.azurerm_resource_group.student.name
  virtual_network_name = azurerm_virtual_network.linux.name
  address_prefixes     = ["10.70.1.0/24"]
}

resource "azurerm_network_security_group" "linux" {
  name                = "${var.vm_name}-nsg"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.student.name

  security_rule {
    name                       = "Allow-SSH-From-Student"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.ssh_source_address_prefix
    destination_address_prefix = "*"
  }
}

resource "azurerm_public_ip" "linux" {
  name                = "${var.vm_name}-pip"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.student.name
  allocation_method   = "Static"
  sku                 = "Standard"
  ip_version          = "IPv4"
}

resource "azurerm_network_interface" "linux" {
  name                = "${var.vm_name}-nic"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.student.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.linux.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.linux.id
  }
}

resource "azurerm_network_interface_security_group_association" "linux" {
  network_interface_id      = azurerm_network_interface.linux.id
  network_security_group_id = azurerm_network_security_group.linux.id
}

resource "azurerm_linux_virtual_machine" "linux" {
  name                            = var.vm_name
  computer_name                   = var.vm_name
  resource_group_name             = data.azurerm_resource_group.student.name
  location                        = var.location
  size                            = var.vm_size
  admin_username                  = var.admin_username
  disable_password_authentication = true

  network_interface_ids = [azurerm_network_interface.linux.id]

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.admin_ssh_public_key
  }

  os_disk {
    name                 = "${var.vm_name}-osdisk"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  boot_diagnostics {}
}
