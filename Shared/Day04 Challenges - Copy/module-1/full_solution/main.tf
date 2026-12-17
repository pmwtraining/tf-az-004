provider "azurerm" {
  features {}
}

provider "tls" {}

locals {
  rootname         = "pmwtf-${var.yourname}-${var.location}"
  trimmed_rootname = "pmwtf${var.yourname}${var.location}"
  tags = {
    "costCenter" = "BrightCubesInternal"
    "owner"      = var.yourname
    "region"     = var.location
  }
}

data "azurerm_client_config" "current" {}

resource "azurerm_resource_group" "pmwtf-rg" {
  name     = "${local.rootname}-rg"
  location = var.location
  tags     = local.tags
}f

resource "azurerm_storage_account" "pmwtf-sa" {
  name                = "${local.trimmed_rootname}sa"
  resource_group_name = azurerm_resource_group.pmwtf-rg.name
  location            = var.location
  tags                = local.tags

  account_tier             = "Standard"
  account_replication_type = "LRS"
}

data "azurerm_virtual_network" "pmwtf-vnet" {
  name                = "pmwtf-workshop-vnet"
  resource_group_name = "pmwtf-workshop-rg"
}

resource "azurerm_subnet" "pmwtf-subnet" {
  name                 = "${local.rootname}-subnet"
  resource_group_name  = data.azurerm_virtual_network.pmwtf-vnet.resource_group_name
  virtual_network_name = data.azurerm_virtual_network.pmwtf-vnet.name
  address_prefixes     = ["10.0.90.0/24"]
}

resource "azurerm_public_ip" "pmwtf-pip" {
  name                = "${local.rootname}-pip"
  location            = var.location
  resource_group_name = azurerm_resource_group.pmwtf-rg.name
  allocation_method   = "Dynamic"
  tags                = local.tags
}

resource "azurerm_network_interface" "pmwtf-nic" {
  name                = "${local.rootname}-nic"
  location            = var.location
  resource_group_name = azurerm_resource_group.pmwtf-rg.name
  tags                = local.tags

  ip_configuration {
    name                          = "${local.rootname}-nic-cfg"
    subnet_id                     = azurerm_subnet.pmwtf-subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.pmwtf-pip.id
  }
}

resource "tls_private_key" "pmwtf-ssh-key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "azurerm_linux_virtual_machine" "pmwtf-vm" {
  name                  = "${local.rootname}-vm"
  location              = var.location
  resource_group_name   = azurerm_resource_group.pmwtf-rg.name
  size                  = "Standard_B2ms"
  network_interface_ids = [azurerm_network_interface.pmwtf-nic.id]
  admin_username        = var.yourname
  computer_name         = local.trimmed_rootname
  tags                  = local.tags

  admin_ssh_key {
    username   = var.yourname
    public_key = tls_private_key.pmwtf-ssh-key.public_key_openssh
  }
  disable_password_authentication = true

  # admin_password = "ThisWasSuchACoolWorkshop!1!"
  # disable_password_authentication = false

  source_image_reference {
    publisher = "Canonical"
    offer     = "UbuntuServer"
    sku       = "18.04-LTS"
    version   = "latest"
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  boot_diagnostics {
    storage_account_uri = azurerm_storage_account.pmwtf-sa.primary_blob_endpoint
  }
}