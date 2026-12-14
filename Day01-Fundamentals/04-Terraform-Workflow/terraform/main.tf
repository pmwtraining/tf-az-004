data "azurerm_resource_group" "student" {
  name = var.resource_group_name
}

resource "azurerm_storage_account" "lab04" {
  name                     = var.storage_account_name
  resource_group_name      = data.azurerm_resource_group.student.name
  location                 = data.azurerm_resource_group.student.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"
  min_tls_version          = "TLS1_2"

  allow_nested_items_to_be_public = false

  tags = {
    Course      = "Terraform-Associate-004"
    Lab         = "Lab04-Terraform-Workflow"
    Student     = var.resource_group_name
    Environment = "Training"
  }

  lifecycle {
    precondition {
      condition     = lower(data.azurerm_resource_group.student.location) == lower(var.location)
      error_message = "The assigned student resource group is not in the expected region."
    }
  }
}
