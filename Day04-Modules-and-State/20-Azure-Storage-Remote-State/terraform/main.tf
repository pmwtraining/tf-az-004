data "azurerm_resource_group" "student" {
  name = var.resource_group_name
}

data "azurerm_storage_account" "student" {
  name                = var.storage_account_name
  resource_group_name = data.azurerm_resource_group.student.name
}

resource "azurerm_storage_container" "demo" {
  name                  = var.container_name
  storage_account_id    = data.azurerm_storage_account.student.id
  container_access_type = "private"
}
