data "azurerm_resource_group" "student" {
  name = var.resource_group_name
}

data "azurerm_virtual_network" "training" {
  name                = var.vnet_name
  resource_group_name = data.azurerm_resource_group.student.name
}

data "azurerm_subnet" "app" {
  name                 = var.subnet_name
  virtual_network_name = data.azurerm_virtual_network.training.name
  resource_group_name  = data.azurerm_resource_group.student.name
}

resource "azurerm_network_interface" "vm" {
  name                = var.nic_name
  location            = var.location
  resource_group_name = data.azurerm_resource_group.student.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = data.azurerm_subnet.app.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "vm" {
  name                            = var.vm_name
  computer_name                   = var.vm_name
  resource_group_name             = data.azurerm_resource_group.student.name
  location                        = var.location
  size                            = var.vm_size
  admin_username                  = var.admin_username
  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.vm.id
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.admin_ssh_public_key
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  os_disk {
    name                 = "${var.vm_name}-osdisk"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  custom_data = base64encode(file("${path.module}/cloud-init.yaml"))

  boot_diagnostics {}

  tags = {
    Course  = "PMWI-TF004"
    Module  = "14"
    Student = var.resource_group_name
  }
}
