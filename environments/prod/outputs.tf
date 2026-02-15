output "hub_vnet_id" {
  description = "Resource ID of the Hub VNet"
  value       = module.hub_vnet.vnet_id
}

output "firewall_private_ip" {
  description = "Private IP of the Azure Firewall"
  value       = module.firewall.firewall_private_ip
}

output "firewall_public_ip" {
  description = "Public IP of the Azure Firewall"
  value       = module.firewall.firewall_public_ip
}

output "vpn_gateway_public_ip" {
  description = "Public IP of the VPN Gateway"
  value       = module.vpn_gateway.gateway_public_ip
}

output "spoke_vnet_ids" {
  description = "Map of spoke name to VNet resource ID"
  value       = { for k, v in module.spokes : k => v.vnet_id }
}

output "spoke_workload_subnet_ids" {
  description = "Map of spoke name to workload subnet ID"
  value       = { for k, v in module.spokes : k => v.workload_subnet_id }
}
