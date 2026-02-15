environment = "dev"
location    = "westeurope"

# Hub networking
hub_address_space        = "10.0.0.0/16"
firewall_subnet_prefix   = "10.0.1.0/26"
gateway_subnet_prefix    = "10.0.2.0/27"
management_subnet_prefix = "10.0.3.0/24"
firewall_sku_tier        = "Standard"

# VPN Gateway
vpn_gateway_sku = "VpnGw1"
vpn_enable_bgp  = false

# On-premises (leave empty to skip S2S VPN)
onprem_gateway_ip     = ""
onprem_address_spaces = []

# Security
admin_cidr = "0.0.0.0/0"

# Spokes
spokes = [
  {
    name                   = "workload"
    address_space          = "10.1.0.0/16"
    workload_subnet_prefix = "10.1.1.0/24"
  },
  {
    name                   = "dmz"
    address_space          = "10.2.0.0/16"
    workload_subnet_prefix = "10.2.1.0/24"
  }
]
