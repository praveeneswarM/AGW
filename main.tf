terraform {
  required_version = ">= 1.6.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

module "rg" {
  source = "./modules/rg"

  name     = var.rg.name
  location = var.rg.location
}

module "vnet" {
  source = "./modules/vnet"

  name                = var.vnet.name
  location            = var.rg.location
  resource_group_name = module.rg.name
  address_space       = var.vnet.address_space
}

module "subnet_appgw" {
  source = "./modules/subnet"

  name                 = var.subnets.appgw.name
  resource_group_name  = module.rg.name
  virtual_network_name = module.vnet.name
  address_prefixes     = var.subnets.appgw.address_prefixes
}

module "subnet_vm" {
  source = "./modules/subnet"

  name                 = var.subnets.vm.name
  resource_group_name  = module.rg.name
  virtual_network_name = module.vnet.name
  address_prefixes     = var.subnets.vm.address_prefixes
}

module "nsg_vm" {
  source = "./modules/nsg"

  name                = var.nsg_vm.name
  location            = var.rg.location
  resource_group_name = module.rg.name
  security_rules      = var.nsg_vm.security_rules
}

module "nsg_assoc_vm_subnet" {
  source = "./modules/subnet_nsg_association"

  subnet_id                 = module.subnet_vm.id
  network_security_group_id = module.nsg_vm.id
}

module "pip_nat" {
  source = "./modules/public_ip"

  name                = var.public_ips.nat.name
  location            = var.rg.location
  resource_group_name = module.rg.name
  sku                 = var.public_ips.nat.sku
  allocation_method   = var.public_ips.nat.allocation_method
  zones               = var.public_ips.nat.zones
}

module "nat" {
  source = "./modules/nat_gateway"

  name                = var.nat.name
  location            = var.rg.location
  resource_group_name = module.rg.name
  public_ip_ids       = [module.pip_nat.id]
}

module "nat_assoc_vm_subnet" {
  source = "./modules/subnet_nat_gateway_association"

  subnet_id      = module.subnet_vm.id
  nat_gateway_id = module.nat.id
}

module "frontend_vm" {
  source = "./modules/linux_vm"

  name                = var.vms.frontend.name
  location            = var.rg.location
  resource_group_name = module.rg.name
  zone                = var.vms.frontend.zone

  subnet_id                     = module.subnet_vm.id
  network_security_group_id     = module.nsg_vm.id
  private_ip_address_allocation = "Dynamic"

  size               = var.vms.frontend.size
  admin_username     = var.vms.frontend.admin_username
  admin_password     = var.vms.frontend.admin_password
  custom_data_base64 = base64encode(var.vms.frontend.custom_data)
}

module "api_vm" {
  source = "./modules/linux_vm"

  name                = var.vms.api.name
  location            = var.rg.location
  resource_group_name = module.rg.name
  zone                = var.vms.api.zone

  subnet_id                     = module.subnet_vm.id
  network_security_group_id     = module.nsg_vm.id
  private_ip_address_allocation = "Dynamic"

  size               = var.vms.api.size
  admin_username     = var.vms.api.admin_username
  admin_password     = var.vms.api.admin_password
  custom_data_base64 = base64encode(var.vms.api.custom_data)
}

module "pip_appgw" {
  source = "./modules/public_ip"

  name                = var.public_ips.appgw.name
  location            = var.rg.location
  resource_group_name = module.rg.name
  sku                 = var.public_ips.appgw.sku
  allocation_method   = var.public_ips.appgw.allocation_method
  zones               = var.public_ips.appgw.zones
}

module "waf_policy" {
  source = "./modules/waf_policy"

  name                = var.waf_policy.name
  location            = var.rg.location
  resource_group_name = module.rg.name
  mode                = var.waf_policy.mode
}

module "appgw" {
  source = "./modules/application_gateway_waf_v2"

  name                = var.appgw.name
  location            = var.rg.location
  resource_group_name = module.rg.name

  subnet_id             = module.subnet_appgw.id
  frontend_public_ip_id = module.pip_appgw.id
  waf_policy_id         = module.waf_policy.id

  backend_pools = {
    frontend = {
      name         = "frontend-pool"
      ip_addresses = [module.frontend_vm.private_ip_address]
    }
    api = {
      name         = "api-pool"
      ip_addresses = [module.api_vm.private_ip_address]
    }
  }

  listeners = {
    fitness = {
      name      = "fitness-listener"
      host_name = var.domains.fitness
    }
    organic = {
      name      = "organic-listener"
      host_name = var.domains.organic
    }
  }

  routing_rules = {
    fitness = {
      name             = "fitness-rule"
      listener_key     = "fitness"
      backend_pool_key = "frontend"
      priority         = 100
    }
    organic = {
      name             = "organic-rule"
      listener_key     = "organic"
      backend_pool_key = "api"
      priority         = 110
    }
  }
}
