# ==============================================================================
# ROOT MODULE: Reusing 'modules/azure-network' Across Environments
# ==============================================================================

module "dev_network" {
  source = "./modules/azure-network"

  project_name       = "azlabs"
  environment        = "dev"
  location           = "East US"
  vnet_address_space = ["10.22.0.0/16"]
  enable_nsg         = true

  subnets = {
    web = { address_prefixes = ["10.22.1.0/24"] }
    app = { address_prefixes = ["10.22.2.0/24"] }
  }

  tags = {
    Day        = "22"
    CostCenter = "Engineering-Dev"
  }
}

module "prod_network" {
  source = "./modules/azure-network"

  project_name       = "azlabs"
  environment        = "prod"
  location           = "East US"
  vnet_address_space = ["10.23.0.0/16"]
  enable_nsg         = true

  subnets = {
    web  = { address_prefixes = ["10.23.1.0/24"] }
    app  = { address_prefixes = ["10.23.2.0/24"] }
    data = { address_prefixes = ["10.23.3.0/24"] }
  }

  tags = {
    Day        = "22"
    CostCenter = "Engineering-Prod"
  }
}
