variable "vnet_name" {
  description = "Name of the Hub Virtual Network"
  type        = string
}

variable "location" {
  description = "Azure region for the Hub VNet"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "address_space" {
  description = "Address space for the Hub VNet (e.g. [\"10.0.0.0/16\"])"
  type        = list(string)
}

variable "firewall_subnet_prefix" {
  description = "Address prefix for the AzureFirewallSubnet (min /26)"
  type        = string
}

variable "gateway_subnet_prefix" {
  description = "Address prefix for the GatewaySubnet (min /27)"
  type        = string
}

variable "management_subnet_prefix" {
  description = "Address prefix for the ManagementSubnet"
  type        = string
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}
