variable "gateway_name" {
  description = "Name of the VPN Gateway"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "gateway_subnet_id" {
  description = "Resource ID of the GatewaySubnet"
  type        = string
}

variable "sku" {
  description = "SKU of the VPN Gateway (VpnGw1, VpnGw2, VpnGw3)"
  type        = string
  default     = "VpnGw1"
}

variable "enable_bgp" {
  description = "Enable BGP for the VPN Gateway"
  type        = bool
  default     = false
}

variable "local_network_gateway_address" {
  description = "Public IP of the on-premises VPN device (leave empty to skip S2S setup)"
  type        = string
  default     = ""
}

variable "local_network_address_spaces" {
  description = "On-premises address spaces reachable through the VPN"
  type        = list(string)
  default     = []
}

variable "shared_key" {
  description = "Pre-shared key for the S2S VPN connection"
  type        = string
  sensitive   = true
  default     = ""
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}
