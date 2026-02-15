output "vnet_id" {
  description = "Resource ID of the Hub VNet"
  value       = azurerm_virtual_network.hub.id
}

output "vnet_name" {
  description = "Name of the Hub VNet"
  value       = azurerm_virtual_network.hub.name
}

output "firewall_subnet_id" {
  description = "Resource ID of the AzureFirewallSubnet"
  value       = azurerm_subnet.firewall.id
}

output "gateway_subnet_id" {
  description = "Resource ID of the GatewaySubnet"
  value       = azurerm_subnet.gateway.id
}

output "management_subnet_id" {
  description = "Resource ID of the ManagementSubnet"
  value       = azurerm_subnet.management.id
}
