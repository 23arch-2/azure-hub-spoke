output "gateway_id" {
  description = "Resource ID of the VPN Gateway"
  value       = azurerm_virtual_network_gateway.this.id
}

output "gateway_public_ip" {
  description = "Public IP address of the VPN Gateway"
  value       = azurerm_public_ip.vpn_gw.ip_address
}
