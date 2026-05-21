output "resource_group_name" {
  value = module.rg.name
}

output "vnet_name" {
  value = module.vnet.name
}

output "appgw_public_ip" {
  value = module.pip_appgw.ip_address
}

output "frontend_vm_private_ip" {
  value = module.frontend_vm.private_ip_address
}

output "api_vm_private_ip" {
  value = module.api_vm.private_ip_address
}

output "dns_a_records" {
  value = {
    fitness = {
      type  = "A"
      host  = "fitness"
      value = module.pip_appgw.ip_address
    }
    organic = {
      type  = "A"
      host  = "organic"
      value = module.pip_appgw.ip_address
    }
  }
}

