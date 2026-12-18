terraform {
  backend "azurerm" {
    resource_group_name  = "xxx-rg"
    storage_account_name = "student01sa"
    container_name       = "tfstates"
    key                  = "peter.terraform.tfstate"
  }
}