resource "azurerm_public_ip" "vpn_gw" {
  name                = "${var.gateway_name}-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_virtual_network_gateway" "this" {
  name                = var.gateway_name
  location            = var.location
  resource_group_name = var.resource_group_name
  type                = "Vpn"
  vpn_type            = "RouteBased"
  sku                 = var.sku
  active_active       = false
  enable_bgp          = var.enable_bgp
  tags                = var.tags

  ip_configuration {
    name                 = "vnetGatewayConfig"
    public_ip_address_id = azurerm_public_ip.vpn_gw.id
    subnet_id            = var.gateway_subnet_id
  }
}

# Local network gateway (on-premises representation)
resource "azurerm_local_network_gateway" "onprem" {
  count               = var.local_network_gateway_address != "" ? 1 : 0
  name                = "${var.gateway_name}-lng"
  location            = var.location
  resource_group_name = var.resource_group_name
  gateway_address     = var.local_network_gateway_address
  address_space       = var.local_network_address_spaces
  tags                = var.tags
}

# Site-to-Site VPN connection
resource "azurerm_virtual_network_gateway_connection" "s2s" {
  count                      = var.local_network_gateway_address != "" ? 1 : 0
  name                       = "${var.gateway_name}-s2s-conn"
  location                   = var.location
  resource_group_name        = var.resource_group_name
  type                       = "IPsec"
  virtual_network_gateway_id = azurerm_virtual_network_gateway.this.id
  local_network_gateway_id   = azurerm_local_network_gateway.onprem[0].id
  shared_key                 = var.shared_key
  tags                       = var.tags
}
