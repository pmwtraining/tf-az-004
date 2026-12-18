provider "azurerm" {
  features {}
}

provider "tls" {}

module "pmwitf_vm" {
  source = "./modules/pmwitf_vm_module"

  location      = "uk south"
  yourname      = "Peter
  my_ip_address = "45.94.174.33"
  additional_tags = {
    "MyTerraformSkillLevel" = "low"
  }
  allowOfficeVPN = true
  enable_vm_shutdown = true
  vm_shutdown_time   = 2000
  data_disks = {
      1 = {
        name = "smalldatadisk"
        size = 128
      },
      2 = {
        name = "bigdatadisk"
        size = 256
      }
  }
}

moved {
  from = tls_private_key.pmwitf-ssh-key
  to   = module.pmwitf_vm.tls_private_key.pmwitf-ssh-key
}

moved {
  from = azurerm_resource_group.pmwitf-rg
  to   = module.pmwitf_vm.azurerm_resource_group.pmwitf-rg
}