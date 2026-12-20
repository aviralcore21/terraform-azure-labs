# ==============================================================================
# ROOT MODULE OUTPUTS (Exposing Child Module Outputs)
# ==============================================================================

output "dev_vnet_id" {
  description = "Virtual Network ID returned by the dev_network module instance"
  value       = module.dev_network.vnet_id
}

output "dev_subnet_ids" {
  description = "Subnet IDs returned by the dev_network module instance"
  value       = module.dev_network.subnet_ids
}

output "prod_vnet_id" {
  description = "Virtual Network ID returned by the prod_network module instance"
  value       = module.prod_network.vnet_id
}

output "prod_subnet_ids" {
  description = "Subnet IDs returned by the prod_network module instance"
  value       = module.prod_network.subnet_ids
}
