# Azure Hub-and-Spoke Network Topology

Production-ready Terraform implementation of an Azure Hub-and-Spoke network topology with Azure Firewall, VPN Gateway, and Network Security Groups.

## Architecture

```mermaid
graph TB
    subgraph On-Premises
        ON[On-Prem Network<br/>192.168.0.0/16]
    end

    subgraph Azure["Azure Cloud"]
        subgraph Hub["Hub VNet (10.0.0.0/16)"]
            FW[Azure Firewall<br/>AzureFirewallSubnet<br/>10.0.1.0/26]
            VPN[VPN Gateway<br/>GatewaySubnet<br/>10.0.2.0/27]
            MGMT[Management Subnet<br/>10.0.3.0/24]
            NSG_MGMT[NSG: mgmt]
        end

        subgraph Spoke1["Spoke 1 – Workload (10.1.0.0/16)"]
            WL1[Workload Subnet<br/>10.1.1.0/24]
            NSG1[NSG: workload]
            RT1[UDR → Firewall]
        end

        subgraph Spoke2["Spoke 2 – DMZ (10.2.0.0/16)"]
            WL2[Workload Subnet<br/>10.2.1.0/24]
            NSG2[NSG: dmz]
            RT2[UDR → Firewall]
        end
    end

    ON -- "S2S VPN / IPsec" --> VPN
    VPN --> FW
    MGMT -.- NSG_MGMT
    FW <-- "Peering" --> Spoke1
    FW <-- "Peering" --> Spoke2
    WL1 -.- NSG1
    WL1 -.- RT1
    WL2 -.- NSG2
    WL2 -.- RT2

    style Hub fill:#4a90d9,color:#fff
    style Spoke1 fill:#7bc67e,color:#fff
    style Spoke2 fill:#7bc67e,color:#fff
    style On-Premises fill:#d9534f,color:#fff
```

### Traffic Flow

```
Spoke → Spoke:   Spoke A → UDR → Azure Firewall → Spoke B
Spoke → Internet: Spoke → UDR → Azure Firewall → Internet
Spoke → On-Prem:  Spoke → UDR → Azure Firewall → VPN Gateway → On-Prem
On-Prem → Spoke:  On-Prem → VPN Gateway → Azure Firewall → Spoke
```

## Design Decisions

### Why Hub-and-Spoke?

| Decision | Rationale |
|---|---|
| **Hub-and-Spoke over flat VNet** | Central control of network traffic, shared services (Firewall, VPN) without duplication, clear security boundary between workloads |
| **Azure Firewall as NVA** | Native Azure service with built-in HA, no third-party licensing, integrated with Azure Monitor, supports both L3-L7 filtering |
| **VPN Gateway in Hub** | Single point of hybrid connectivity, shared across all spokes, reduces cost vs. per-spoke gateways |
| **UDR forcing traffic through Firewall** | All east-west and north-south traffic is inspected, enables centralized logging and policy enforcement |
| **NSGs per subnet** | Defense-in-depth: even if Firewall is misconfigured, NSGs provide a second layer of network filtering |
| **Firewall Policy (not classic rules)** | Policy-based management supports rule inheritance, reusable rule collections, better suited for multi-environment setups |
| **Separate address spaces per environment** | dev (`10.0.0.0/16`) and prod (`10.100.0.0/16`) never overlap, enabling future peering between environments if needed |
| **BGP enabled in prod** | Dynamic route exchange with on-premises, automatic failover, required for ExpressRoute coexistence |
| **Premium Firewall in prod** | TLS inspection, IDPS, URL filtering – essential for production security compliance |

### Why not Azure Virtual WAN?

Virtual WAN is a managed hub service that simplifies large-scale deployments. We chose the classic Hub-and-Spoke because:
- Full control over routing and firewall rules
- Lower cost for smaller deployments (< 10 spokes)
- No dependency on Microsoft-managed hub infrastructure
- Easier to customize for specific compliance requirements

## Project Structure

```
.
├── modules/
│   ├── hub-vnet/          # Hub VNet with Firewall, Gateway, Management subnets
│   ├── spoke-vnet/        # Spoke VNet with peering, UDR, and workload subnet
│   ├── firewall/          # Azure Firewall with Policy and default rule collections
│   ├── vpn-gateway/       # VPN Gateway with optional S2S connection
│   └── nsg/               # Reusable NSG with dynamic security rules
├── environments/
│   ├── dev/               # Development environment configuration
│   │   ├── main.tf        # Root module composing all modules
│   │   ├── variables.tf   # Input variables with dev defaults
│   │   ├── outputs.tf     # Exported values
│   │   ├── locals.tf      # Tags and computed values
│   │   └── terraform.tfvars
│   └── prod/              # Production environment configuration
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       ├── locals.tf
│       └── terraform.tfvars
├── .github/
│   └── workflows/
│       └── terraform.yml  # CI/CD pipeline (validate → plan → apply)
└── README.md
```

## Prerequisites

- [Terraform](https://www.terraform.io/downloads) >= 1.5.0
- [Azure CLI](https://docs.microsoft.com/en-us/cli/azure/install-azure-cli) >= 2.50
- An Azure subscription with Contributor permissions
- Azure Storage Account for Terraform remote state

## Quick Start

```bash
# 1. Authenticate
az login
az account set --subscription "<SUBSCRIPTION_ID>"

# 2. Initialize (dev environment)
cd environments/dev
terraform init

# 3. Review the plan
terraform plan

# 4. Apply
terraform apply
```

## Module Reference

### hub-vnet

| Variable | Description | Required |
|---|---|---|
| `vnet_name` | Name of the Hub VNet | yes |
| `location` | Azure region | yes |
| `resource_group_name` | Resource group name | yes |
| `address_space` | Hub VNet CIDR list | yes |
| `firewall_subnet_prefix` | AzureFirewallSubnet CIDR (min /26) | yes |
| `gateway_subnet_prefix` | GatewaySubnet CIDR (min /27) | yes |
| `management_subnet_prefix` | ManagementSubnet CIDR | yes |

### firewall

| Variable | Description | Default |
|---|---|---|
| `firewall_name` | Name of the Azure Firewall | required |
| `subnet_id` | AzureFirewallSubnet resource ID | required |
| `sku_tier` | Standard or Premium | `Standard` |
| `spoke_address_prefixes` | Spoke CIDRs for inter-spoke rules | `[]` |

### vpn-gateway

| Variable | Description | Default |
|---|---|---|
| `gateway_name` | Name of the VPN Gateway | required |
| `gateway_subnet_id` | GatewaySubnet resource ID | required |
| `sku` | VpnGw1, VpnGw2, VpnGw3 | `VpnGw1` |
| `enable_bgp` | Enable BGP routing | `false` |
| `local_network_gateway_address` | On-prem VPN IP (empty = skip S2S) | `""` |
| `shared_key` | IPsec pre-shared key | `""` |

### spoke-vnet

| Variable | Description | Default |
|---|---|---|
| `vnet_name` | Name of the Spoke VNet | required |
| `address_space` | Spoke VNet CIDR list | required |
| `workload_subnet_prefix` | Workload subnet CIDR | required |
| `hub_vnet_id` | Hub VNet resource ID | required |
| `firewall_private_ip` | Azure Firewall private IP for UDR | required |
| `use_remote_gateways` | Use Hub VPN Gateway from spoke | `false` |

### nsg

| Variable | Description | Default |
|---|---|---|
| `nsg_name` | Name of the NSG | required |
| `subnet_id` | Subnet to associate (empty = skip) | `""` |
| `security_rules` | List of security rule objects | `[]` |

## CI/CD Pipeline

The GitHub Actions workflow (`.github/workflows/terraform.yml`) provides:

| Stage | Trigger | Action |
|---|---|---|
| **Validate** | PR + push | `terraform fmt -check`, `terraform validate` |
| **Plan** | PR + push | `terraform plan` with output posted as PR comment |
| **Apply dev** | push to main | `terraform apply` to dev environment |
| **Apply prod** | push to main (after dev succeeds) | `terraform apply` to prod with manual approval gate |

### Required GitHub Secrets

| Secret | Description |
|---|---|
| `ARM_CLIENT_ID` | Azure Service Principal App ID |
| `ARM_CLIENT_SECRET` | Azure Service Principal Secret |
| `ARM_SUBSCRIPTION_ID` | Azure Subscription ID |
| `ARM_TENANT_ID` | Azure AD Tenant ID |

## Outputs

| Output | Description |
|---|---|
| `hub_vnet_id` | Resource ID of the Hub VNet |
| `firewall_private_ip` | Private IP of Azure Firewall (for UDR configuration) |
| `firewall_public_ip` | Public IP of Azure Firewall |
| `vpn_gateway_public_ip` | Public IP of VPN Gateway (share with on-prem team) |
| `spoke_vnet_ids` | Map of spoke names to VNet IDs |
| `spoke_workload_subnet_ids` | Map of spoke names to workload subnet IDs |

## Network Address Plan

| Network | Environment | CIDR |
|---|---|---|
| Hub VNet | dev | `10.0.0.0/16` |
| AzureFirewallSubnet | dev | `10.0.1.0/26` |
| GatewaySubnet | dev | `10.0.2.0/27` |
| ManagementSubnet | dev | `10.0.3.0/24` |
| Spoke: workload | dev | `10.1.0.0/16` |
| Spoke: dmz | dev | `10.2.0.0/16` |
| Hub VNet | prod | `10.100.0.0/16` |
| AzureFirewallSubnet | prod | `10.100.1.0/26` |
| GatewaySubnet | prod | `10.100.2.0/27` |
| ManagementSubnet | prod | `10.100.3.0/24` |
| Spoke: app | prod | `10.101.0.0/16` |
| Spoke: data | prod | `10.102.0.0/16` |
| Spoke: dmz | prod | `10.103.0.0/16` |
