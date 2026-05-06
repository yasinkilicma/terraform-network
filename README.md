# Terraform Network Infrastructure

Network Infrastructure as Code (IaC) project using Terraform for managing Cisco, Juniper, and Fortinet network devices. Automates router, switch, and firewall configuration lifecycle management.

## Overview

This project provides production-ready Terraform configurations for:
- **Cisco IOS/IOS-XE** routers and switches
- **Juniper SRX** firewalls
- **Fortinet FortiGate** firewalls
- **Generic** network device provisioning

## Project Structure

```
terraform-network/
├── main.tf                    # Provider configuration
├── providers.tf              # Multi-vendor providers
├── variables.tf              # Shared variables
├── terraform.tfvars.example  # Example values
├── modules/
│   ├── router/               # Cisco/Juniper router module
│   ├── switch/               # Layer 2/3 switch module
│   └── firewall/             # Firewall module
├── environments/
│   ├── dev/                 # Development environment
│   └── prod/                # Production environment
├── examples/
│   ├── cisco-ios-router/    # Cisco router example
│   └── juniper-srx-firewall/ # Juniper firewall example
└── docs/
    └── architecture.md
```

## Prerequisites

- Terraform 1.5+
- Provider credentials (Cisco DCS, Juniper Junos, Fortinet FortiOS)
- SSH access to network devices
- Appropriate licensing for APIs

## Quick Start

### Initialize Terraform

```bash
cd terraform-network
terraform init

# Plan changes
terraform plan -var-file="environments/dev/terraform.tfvars"

# Apply configuration
terraform apply -var-file="environments/dev/terraform.tfvars"
```

### Configure Credentials

```bash
# Set environment variables
export CISCO_DNA_CENTER_TOKEN="your_token"
export JUNIPER_HOST="192.168.1.1"
export JUNIPER_USER="admin"
export JUNIPER_PASSWORD="your_password"
```

## Features

| Feature | Description |
|---------|-------------|
| **Router Management** | Interface config, routing protocols (OSPF, BGP), static routes |
| **Switch Management** | VLANs, STP, port channels, LACP |
| **Firewall Rules** | Security policy, NAT, zone-based policies |
| **State Management** | Remote state with Terraform Cloud or S3 backend |
| **Environment Separation** | Dev/Prod isolation via workspaces |

## Module Usage

### Router Module

```hcl
module "cisco_router" {
  source = "./modules/router"

  hostname       = "core-rtr-01"
  device_type    = "cisco_ios"
  management_ip  = "192.168.1.10"
  interfaces = [
    { name = "GigabitEthernet0/0", address = "10.0.0.1/30" },
    { name = "GigabitEthernet0/1", address = "10.0.1.1/30" },
  ]

  routing = {
    bgp_asn         = 65001
    bgp_neighbors   = ["10.0.0.2"]
    ospf_area       = "0"
  }

  ntp_servers    = ["192.168.100.1", "192.168.100.2"]
  dns_servers    = ["1.1.1.1", "8.8.8.8"]
}
```

### Switch Module

```hcl
module "cisco_switch" {
  source = "./modules/switch"

  hostname  = "dist-switch-01"
  vlans     = [10, 20, 30, 99]
  trunk_ports = ["Gi1/0/1", "Gi1/0/2"]
  access_ports = {
    "Gi1/0/10" = 10
    "Gi1/0/11" = 20
  }
}
```

### Firewall Module

```hcl
module "juniper_firewall" {
  source = "./modules/firewall"

  hostname       = "fw-edge-01"
  device_type    = "juniper_srx"
  management_ip  = "192.168.1.20"

  security_policies = [
    {
      name        = "trust-to-untrust"
      from_zone   = "trust"
      to_zone     = "untrust"
      source_addr = ["any"]
      dest_addr   = ["any"]
      application = ["any"]
      action      = "permit"
    }
  ]
}
```

## Environments

### Development (`environments/dev/`)

```bash
cd environments/dev
terraform workspace new dev
terraform plan -out=dev.tfplan
terraform apply dev.tfplan
```

### Production (`environments/prod/`)

```bash
cd environments/prod
terraform workspace new prod
terraform plan -out=prod.tfplan
terraform apply prod.tfplan
# Requires approval for production changes
```

## Backend Configuration

Remote state for team collaboration:

```hcl
terraform {
  backend "s3" {
    bucket = "network-terraform-state"
    key    = "prod/network.tfstate"
    region = "eu-central-1"
    dynamodb_table = "terraform-locks"
  }
}
```

## Security Considerations

- **Secrets Management**: Use Vault or environment variables for credentials
- **State Encryption**: Enable encryption at rest for S3 backend
- **Access Control**: IAM roles for Terraform execution
- **Audit Logging**: Enable CloudTrail for AWS API calls
- **State Files**: Never commit `.tfstate` files

## Troubleshooting

```bash
# View Terraform version
terraform version

# Validate configuration
terraform validate

# Format HCL files
terraform fmt -recursive

# Debug provider
TF_LOG=DEBUG terraform plan

# Show current state
terraform show

# List resources
terraform state list
```

## Technologies Used

| Technology | Purpose |
|------------|---------|
| Terraform | Infrastructure as Code |
| Cisco IOS/IOS-XE | Router/Switch OS |
| Juniper JunOS | Router/Firewall OS |
| FortiOS | Fortinet Firewall OS |
| Terraform Cloud | State management |
| S3 + DynamoDB | Remote backend |

## Author

**Yasin Kilic** — Network Specialist & Data Center Engineer

[LinkedIn](https://www.linkedin.com/in/yasin-kilic-cyber-security/?locale=en)