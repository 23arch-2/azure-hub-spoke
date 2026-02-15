resource "azurerm_public_ip" "firewall" {
  name                = "${var.firewall_name}-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_firewall_policy" "this" {
  name                = "${var.firewall_name}-policy"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = var.sku_tier

  dns {
    proxy_enabled = true
  }

  tags = var.tags
}

resource "azurerm_firewall" "this" {
  name                = var.firewall_name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku_name            = "AZFW_VNet"
  sku_tier            = var.sku_tier
  firewall_policy_id  = azurerm_firewall_policy.this.id
  tags                = var.tags

  ip_configuration {
    name                 = "fw-ipconfig"
    subnet_id            = var.subnet_id
    public_ip_address_id = azurerm_public_ip.firewall.id
  }
}

# Default network rule collection – allow spoke-to-spoke via hub
resource "azurerm_firewall_policy_rule_collection_group" "default" {
  name               = "default-rule-collection-group"
  firewall_policy_id = azurerm_firewall_policy.this.id
  priority           = 100

  network_rule_collection {
    name     = "allow-spoke-to-spoke"
    priority = 100
    action   = "Allow"

    rule {
      name                  = "spoke-traffic"
      protocols             = ["Any"]
      source_addresses      = var.spoke_address_prefixes
      destination_addresses = var.spoke_address_prefixes
      destination_ports     = ["*"]
    }
  }

  network_rule_collection {
    name     = "allow-dns"
    priority = 200
    action   = "Allow"

    rule {
      name                  = "dns-udp"
      protocols             = ["UDP"]
      source_addresses      = ["*"]
      destination_addresses = ["*"]
      destination_ports     = ["53"]
    }

    rule {
      name                  = "dns-tcp"
      protocols             = ["TCP"]
      source_addresses      = ["*"]
      destination_addresses = ["*"]
      destination_ports     = ["53"]
    }
  }
}
