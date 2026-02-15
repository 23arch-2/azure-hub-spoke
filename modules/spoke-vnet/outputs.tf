output "vnet_id" {
  description = "Resource ID of the Spoke VNet"
  value       = azurerm_virtual_network.spoke.id
}

output "vnet_name" {
  description = "Name of the Spoke VNet"
  value       = azurerm_virtual_network.spoke.name
}

output "workload_subnet_id" {
  description = "Resource ID of the workload subnet"
  value       = azurerm_subnet.workload.id
}

output "route_table_id" {
  description = "Resource ID of the spoke route table"
  value       = azurerm_route_table.spoke.id
}
