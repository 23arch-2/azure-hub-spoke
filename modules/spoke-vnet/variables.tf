variable "vnet_name" {
  description = "Name of the Spoke Virtual Network"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the spoke resource group"
  type        = string
}

variable "address_space" {
  description = "Address space for the Spoke VNet"
  type        = list(string)
}

variable "workload_subnet_prefix" {
  description = "Address prefix for the workload subnet"
  type        = string
}

variable "hub_vnet_id" {
  description = "Resource ID of the Hub VNet"
  type        = string
}

variable "hub_vnet_name" {
  description = "Name of the Hub VNet (for hub-to-spoke peering)"
  type        = string
}

variable "hub_resource_group_name" {
  description = "Resource group of the Hub VNet"
  type        = string
}

variable "firewall_private_ip" {
  description = "Private IP of the Azure Firewall for UDR"
  type        = string
}

variable "use_remote_gateways" {
  description = "Allow spoke to use Hub VPN Gateway (requires gateway to exist)"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}
