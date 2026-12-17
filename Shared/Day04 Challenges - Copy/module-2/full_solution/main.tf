provider "azurerm" {
  features {}
}

provider "tls" {}

locals {
  rootname         = "pmwitf-${var.yourname}-${var.location}"
  trimmed_rootname = "pmwitf${var.yourname}${var.location}"
  tags = {
    "costCenter" = "BrightCubesInternal"
    "owner"      = var.yourname
    "region"     = var.location
  }
}

data "azurerm_client_config" "current" {}

resource "azurerm_resource_group" "pmwitf-rg" {
  name     = "${local.rootname}-rg"
  location = var.location
  tags     = local.tags
}

resource "azurerm_storage_account" "pmwitf-sa" {
  name                = "${local.trimmed_rootname}sa"
  resource_group_name = azurerm_resource_group.pmwitf-rg.name
  location            = var.location
  tags                = local.tags

  account_tier             = "Standard"
  account_replication_type = "LRS"
}

data "azurerm_virtual_network" "pmwitf-vnet" {
  name                = "pmwitf-workshop-vnet"
  resource_group_name = "pmwitf-workshop-rg"
}

resource "azurerm_subnet" "pmwitf-subnet" {
  name                 = "${local.rootname}-subnet"
  resource_group_name  = data.azurerm_virtual_network.pmwitf-vnet.resource_group_name
  virtual_network_name = data.azurerm_virtual_network.pmwitf-vnet.name
  address_prefixes     = ["10.0.90.0/24"]
  service_endpoints    = ["Microsoft.Storage", "Microsoft.KeyVault"]
}

resource "azurerm_public_ip" "pmwitf-pip" {
  name                = "${local.rootname}-pip"
  location            = var.location
  resource_group_name = azurerm_resource_group.pmwitf-rg.name
  allocation_method   = "Dynamic"
  tags                = local.tags
}

resource "azurerm_network_interface" "pmwitf-nic" {
  name                = "${local.rootname}-nic"
  location            = var.location
  resource_group_name = azurerm_resource_group.pmwitf-rg.name
  tags                = local.tags

  ip_configuration {
    name                          = "${local.rootname}-nic-cfg"
    subnet_id                     = azurerm_subnet.pmwitf-subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.pmwitf-pip.id
  }
}

resource "azurerm_network_security_group" "pmwitf-nsg" {
  name                = "${local.rootname}-nsg"
  location            = var.location
  resource_group_name = azurerm_resource_group.pmwitf-rg.name
  tags                = local.tags
}

resource "azurerm_subnet_network_security_group_association" "pmwitf-nsg_to_subnet" {
  subnet_id                 = azurerm_subnet.pmwitf-subnet.id
  network_security_group_id = azurerm_network_security_group.pmwitf-nsg.id
}

resource "azurerm_network_security_rule" "ssh-access" {
  name                        = "Allow-SSH"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = var.my_ip_address # Your own IP address
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.pmwitf-rg.name
  network_security_group_name = azurerm_network_security_group.pmwitf-nsg.name
}

resource "azurerm_key_vault" "pmwitf-kv" {
  name                = "${local.trimmed_rootname}-kv"
  location            = var.location
  resource_group_name = azurerm_resource_group.pmwitf-rg.name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  sku_name            = "standard"
  tags                = local.tags

  enable_rbac_authorization  = false
  soft_delete_retention_days = 10

  network_acls {
    default_action             = "Deny"
    bypass                     = "AzureServices"
    virtual_network_subnet_ids = [azurerm_subnet.pmwitf-subnet.id]
    ip_rules                   = ["${var.my_ip_address}"] # Your own IP address
  }
}

resource "azurerm_key_vault_access_policy" "pmwitf-kv-current-ap" {
  key_vault_id       = azurerm_key_vault.pmwitf-kv.id
  tenant_id          = data.azurerm_client_config.current.tenant_id
  object_id          = data.azurerm_client_config.current.object_id
  secret_permissions = ["Get", "Set", "List", ]
}

resource "azurerm_key_vault_access_policy" "pmwitf-kv-vm-ap" {
  key_vault_id       = azurerm_key_vault.pmwitf-kv.id
  tenant_id          = data.azurerm_client_config.current.tenant_id
  object_id          = azurerm_linux_virtual_machine.pmwitf-vm.identity[0].principal_id
  secret_permissions = ["Get", "Set", "List", ]
}

resource "tls_private_key" "pmwitf-ssh-key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "azurerm_key_vault_secret" "pmwitf-private-key" {
  name            = "private-key"
  value           = tls_private_key.pmwitf-ssh-key.private_key_openssh
  key_vault_id    = azurerm_key_vault.pmwitf-kv.id
  expiration_date = "2022-12-31T00:00:00Z"
  content_type    = "openssh private key"

  depends_on = [
    azurerm_key_vault_access_policy.pmwitf-kv-current-ap
  ]
}

resource "azurerm_key_vault_secret" "pmwitf-public-key" {
  name            = "public-key"
  value           = tls_private_key.pmwitf-ssh-key.public_key_openssh
  key_vault_id    = azurerm_key_vault.pmwitf-kv.id
  expiration_date = "2022-12-31T00:00:00Z"
  content_type    = "openssh public key"

  depends_on = [
    azurerm_key_vault_access_policy.pmwitf-kv-current-ap
  ]
}

resource "azurerm_linux_virtual_machine" "pmwitf-vm" {
  name                  = "${local.rootname}-vm"
  location              = var.location
  resource_group_name   = azurerm_resource_group.pmwitf-rg.name
  size                  = var.vm_size
  network_interface_ids = [azurerm_network_interface.pmwitf-nic.id]
  admin_username        = var.yourname
  computer_name         = local.trimmed_rootname
  tags                  = local.tags

  admin_ssh_key {
    username   = var.yourname
    public_key = azurerm_key_vault_secret.pmwitf-public-key.value
  }
  disable_password_authentication = true

  # admin_password = "ThisWasSuchagoodWorkshop!1!"
  # disable_password_authentication = false

  source_image_reference {
    publisher = "Canonical"
    offer     = "UbuntuServer"
    sku       = "18.04-LTS"
    version   = "latest"
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = var.os_disk_sku
    disk_size_gb         = var.os_disk_size
  }

  identity {
    type = "SystemAssigned"
  }

  boot_diagnostics {
    storage_account_uri = azurerm_storage_account.pmwitf-sa.primary_blob_endpoint
  }
}

resource "null_resource" "copy-test-file" {
  connection {
    type        = "ssh"
    host        = azurerm_linux_virtual_machine.pmwitf-vm.public_ip_address
    user        = var.yourname
    private_key = azurerm_key_vault_secret.pmwitf-private-key.value
  }

  provisioner "file" {
    source      = "hello_world.sh"
    destination = "/tmp/hello_world.sh"
  }

  provisioner "local-exec" {
    command = "echo ${azurerm_linux_virtual_machine.pmwitf-vm.name} ${azurerm_public_ip.pmwitf-pip.ip_address} >> vm.txt"
  }
}

resource "null_resource" "execute-hello-world" {
  connection {
    type        = "ssh"
    host        = azurerm_linux_virtual_machine.pmwitf-vm.public_ip_address
    user        = var.yourname
    private_key = azurerm_key_vault_secret.pmwitf-private-key.value
  }

  provisioner "remote-exec" {
    inline = ["chmod +x /tmp/hello_world.sh && /tmp/hello_world.sh && rm /tmp/hello_world.sh && cat hello_world.txt"]
  }

  depends_on = [null_resource.copy-test-file]
}