environment = "prod"
location    = "westeurope"

# Hub networking
hub_address_space        = "10.100.0.0/16"
firewall_subnet_prefix   = "10.100.1.0/26"
gateway_subnet_prefix    = "10.100.2.0/27"
management_subnet_prefix = "10.100.3.0/24"
firewall_sku_tier        = "Premium"

# VPN Gateway (higher SKU for prod)
vpn_gateway_sku = "VpnGw2"
vpn_enable_bgp  = true

# On-premises (configure for your S2S VPN)
onprem_gateway_ip     = ""
onprem_address_spaces = []

# Security – restrict to corporate IP range
admin_cidr = "203.0.113.0/24"

# Spokes
spokes = [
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
