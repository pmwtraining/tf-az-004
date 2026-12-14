data "azurerm_resource_group" "student" {
  name = var.resource_group_name
}

resource "azurerm_virtual_network" "lab" {
  name                = "vnet-tf004-multi-vm"
  address_space       = ["10.90.0.0/16"]
  location            = var.location
  resource_group_name = data.azurerm_resource_group.student.name
}

resource "azurerm_subnet" "lab" {
  name                 = "snet-tf004-multi-vm"
  resource_group_name  = data.azurerm_resource_group.student.name
  virtual_network_name = azurerm_virtual_network.lab.name
  address_prefixes     = ["10.90.1.0/24"]
}

resource "azurerm_network_security_group" "lab" {
  name                = "nsg-tf004-multi-vm"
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

resource "azurerm_public_ip" "vm" {
  for_each            = var.vms
  name                = "${each.value.name}-pip"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.student.name
  allocation_method   = "Static"
  sku                 = "Standard"
  ip_version          = "IPv4"
}

resource "azurerm_network_interface" "vm" {
  for_each            = var.vms
  name                = "${each.value.name}-nic"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.student.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.lab.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.vm[each.key].id
  }
}

resource "azurerm_network_interface_security_group_association" "vm" {
  for_each                  = var.vms
  network_interface_id      = azurerm_network_interface.vm[each.key].id
  network_security_group_id = azurerm_network_security_group.lab.id
}

resource "azurerm_linux_virtual_machine" "vm" {
  for_each                        = var.vms
  name                            = each.value.name
  computer_name                   = each.value.name
  resource_group_name             = data.azurerm_resource_group.student.name
  location                        = var.location
  size                            = each.value.size
  admin_username                  = var.admin_username
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.vm[each.key].id]

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.admin_ssh_public_key
  }

  os_disk {
    name                 = "${each.value.name}-osdisk"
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
