variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "prod"
}

variable "location" {
  description = "Azure region for all resources"
  type        = string
  default     = "westeurope"
}

# --- Hub networking ---

variable "hub_address_space" {
  description = "Address space for the Hub VNet"
  type        = string
  default     = "10.100.0.0/16"
}

variable "firewall_subnet_prefix" {
  description = "CIDR for AzureFirewallSubnet (min /26)"
  type        = string
  default     = "10.100.1.0/26"
}

variable "gateway_subnet_prefix" {
  description = "CIDR for GatewaySubnet (min /27)"
  type        = string
  default     = "10.100.2.0/27"
}

variable "management_subnet_prefix" {
  description = "CIDR for ManagementSubnet"
  type        = string
  default     = "10.100.3.0/24"
}

variable "firewall_sku_tier" {
  description = "Firewall SKU tier (Standard or Premium)"
  type        = string
  default     = "Premium"
}

# --- VPN Gateway ---

variable "vpn_gateway_sku" {
  description = "SKU for the VPN Gateway"
  type        = string
  default     = "VpnGw2"
}

variable "vpn_enable_bgp" {
  description = "Enable BGP on the VPN Gateway"
  type        = bool
  default     = true
}

variable "onprem_gateway_ip" {
  description = "Public IP of the on-premises VPN device (leave empty to skip)"
  type        = string
  default     = ""
}

variable "onprem_address_spaces" {
  description = "On-premises address ranges"
  type        = list(string)
  default     = []
}

variable "vpn_shared_key" {
  description = "Pre-shared key for VPN connection"
  type        = string
  sensitive   = true
  default     = ""
}

# --- Security ---

variable "admin_cidr" {
  description = "CIDR allowed for SSH/RDP to management subnet"
  type        = string
}

# --- Spokes ---

variable "spokes" {
  description = "List of spoke VNets to create"
  type = list(object({
    name                   = string
    address_space          = string
    workload_subnet_prefix = string
  }))
  default = [
    {
      name                   = "app"
      address_space          = "10.101.0.0/16"
      workload_subnet_prefix = "10.101.1.0/24"
    },
    {
      name                   = "data"
      address_space          = "10.102.0.0/16"
      workload_subnet_prefix = "10.102.1.0/24"
    },
    {
      name                   = "dmz"
      address_space          = "10.103.0.0/16"
      workload_subnet_prefix = "10.103.1.0/24"
    }
  ]
}
