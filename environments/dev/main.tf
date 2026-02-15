terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-terraform-state"
    storage_account_name = "stterraformstatedev"
    container_name       = "tfstate"
    key                  = "hub-spoke-dev.tfstate"
  }
}

provider "azurerm" {
  features {}
}

# -----------------------------------------------------------------------------
# Resource Group
# -----------------------------------------------------------------------------
resource "azurerm_resource_group" "hub" {
  name     = "rg-hub-${var.environment}"
  location = var.location
  tags     = local.tags
}

# -----------------------------------------------------------------------------
# Hub VNet
# -----------------------------------------------------------------------------
module "hub_vnet" {
  source = "../../modules/hub-vnet"

  vnet_name                = "vnet-hub-${var.environment}"
  location                 = var.location
  resource_group_name      = azurerm_resource_group.hub.name
  address_space            = [var.hub_address_space]
  firewall_subnet_prefix   = var.firewall_subnet_prefix
  gateway_subnet_prefix    = var.gateway_subnet_prefix
  management_subnet_prefix = var.management_subnet_prefix
  tags                     = local.tags
}

# -----------------------------------------------------------------------------
# Azure Firewall
# -----------------------------------------------------------------------------
module "firewall" {
  source = "../../modules/firewall"

  firewall_name          = "afw-hub-${var.environment}"
  location               = var.location
  resource_group_name    = azurerm_resource_group.hub.name
  subnet_id              = module.hub_vnet.firewall_subnet_id
  sku_tier               = var.firewall_sku_tier
  spoke_address_prefixes = [for s in var.spokes : s.address_space]
  tags                   = local.tags
}

# -----------------------------------------------------------------------------
# VPN Gateway
# -----------------------------------------------------------------------------
module "vpn_gateway" {
  source = "../../modules/vpn-gateway"

  gateway_name                  = "vpng-hub-${var.environment}"
  location                      = var.location
  resource_group_name           = azurerm_resource_group.hub.name
  gateway_subnet_id             = module.hub_vnet.gateway_subnet_id
  sku                           = var.vpn_gateway_sku
  enable_bgp                    = var.vpn_enable_bgp
  local_network_gateway_address = var.onprem_gateway_ip
  local_network_address_spaces  = var.onprem_address_spaces
  shared_key                    = var.vpn_shared_key
  tags                          = local.tags
}

# -----------------------------------------------------------------------------
# Management NSG (attached to ManagementSubnet)
# -----------------------------------------------------------------------------
module "management_nsg" {
  source = "../../modules/nsg"

  nsg_name            = "nsg-mgmt-${var.environment}"
  location            = var.location
  resource_group_name = azurerm_resource_group.hub.name
  subnet_id           = module.hub_vnet.management_subnet_id

  security_rules = [
    {
      name                       = "allow-ssh-inbound"
      priority                   = 100
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "22"
      source_address_prefix      = var.admin_cidr
      destination_address_prefix = "*"
    },
    {
      name                       = "allow-rdp-inbound"
      priority                   = 110
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "3389"
      source_address_prefix      = var.admin_cidr
      destination_address_prefix = "*"
    },
    {
      name                       = "deny-all-inbound"
      priority                   = 4096
      direction                  = "Inbound"
      access                     = "Deny"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_range     = "*"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
    }
  ]

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Spoke VNets (created dynamically from var.spokes)
# -----------------------------------------------------------------------------
module "spokes" {
  source   = "../../modules/spoke-vnet"
  for_each = { for s in var.spokes : s.name => s }

  vnet_name               = "vnet-${each.value.name}-${var.environment}"
  location                = var.location
  resource_group_name     = azurerm_resource_group.hub.name
  address_space           = [each.value.address_space]
  workload_subnet_prefix  = each.value.workload_subnet_prefix
  hub_vnet_id             = module.hub_vnet.vnet_id
  hub_vnet_name           = module.hub_vnet.vnet_name
  hub_resource_group_name = azurerm_resource_group.hub.name
  firewall_private_ip     = module.firewall.firewall_private_ip
  use_remote_gateways     = var.onprem_gateway_ip != "" ? true : false
  tags                    = local.tags

  depends_on = [module.vpn_gateway]
}

# -----------------------------------------------------------------------------
# Spoke NSGs (one per spoke workload subnet)
# -----------------------------------------------------------------------------
module "spoke_nsgs" {
  source   = "../../modules/nsg"
  for_each = { for s in var.spokes : s.name => s }

  nsg_name            = "nsg-${each.value.name}-${var.environment}"
  location            = var.location
  resource_group_name = azurerm_resource_group.hub.name
  subnet_id           = module.spokes[each.key].workload_subnet_id

  security_rules = [
    {
      name                       = "allow-https-outbound"
      priority                   = 100
      direction                  = "Outbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "443"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
    },
    {
      name                       = "deny-all-inbound"
      priority                   = 4096
      direction                  = "Inbound"
      access                     = "Deny"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_range     = "*"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
    }
  ]

  tags = local.tags
}
