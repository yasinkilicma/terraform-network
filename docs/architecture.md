# Terraform Network Infrastructure - Architecture Overview

## Overview

This project implements Network Infrastructure as Code (IaC) using Terraform for managing multi-vendor network devices including Cisco IOS/IOS-XE routers, Juniper JunOS firewalls, and Fortinet FortiGate appliances.

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────┐
│                  TERRAFORM WORKSTATION                    │
│                   (Your Laptop/VM)                        │
└─────────────────────────┬───────────────────────────────┘
                          │
            ┌─────────────┴─────────────┐
            │                           │
    ┌───────▼────────┐        ┌─────────▼────────┐
    │  Dev Workspace │        │  Prod Workspace   │
    │  (terraform    │        │  (terraform       │
    │   apply)       │        │   apply)         │
    └───────┬────────┘        └─────────┬────────┘
            │                           │
            │    Remote State (S3)      │
            │    + Locking (DynamoDB)    │
            └─────────────┬─────────────┘
                          │
         ┌────────────────┼────────────────┐
         │                │                │
    ┌────▼────┐     ┌─────▼────┐     ┌─────▼─────┐
    │ Cisco   │     │ Juniper  │     │ Fortinet  │
    │ IOS/IOS-XE│    │ SRX/Junos│     │ FortiGate │
    └─────────┘     └──────────┘     └───────────┘
```

## Project Structure

```
terraform-network/
├── main.tf              # Provider & variable definitions
├── providers.tf         # Multi-vendor provider configs
├── variables.tf         # Shared variables
├── modules/
│   ├── router/          # Router configuration module
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── templates/   # Config templates
│   ├── switch/          # Switch configuration module
│   └── firewall/        # Firewall configuration module
├── environments/
│   ├── dev/            # Development state
│   └── prod/           # Production state
└── examples/           # Reference configurations
```

## Supported Devices

### Cisco

| Platform | OS | Management | Terraform Provider |
|----------|----|------------|---------------------|
| ISR Router | IOS/IOS-XE | REST API / SSH | netascode/cisco |
| Catalyst Switch | NX-OS | REST API / SSH | netascode/cisco |
| ASA Firewall | ASA | REST API / SSH | HashiCorp HTTP Provider |
| Meraki | Meraki Dashboard | API | cisco/meraki |

### Juniper

| Platform | OS | Management | Provider |
|----------|----|------------|----------|
| SRX Firewall | Junos | NETCONF | jeremmfr/junos |
| EX Switch | Junos | NETCONF | jeremmfr/junos |
| MX Router | Junos | NETCONF | jeremmfr/junos |

### Fortinet

| Platform | OS | Management | Provider |
|----------|----|------------|----------|
| FortiGate | FortiOS | REST API | fortinetdev/fortios |

## Workflow

### 1. Initialize Workspace

```bash
terraform init
terraform validate
```

### 2. Plan Changes

```bash
terraform plan -var-file="environments/dev/terraform.tfvars" \
               -out=dev.tfplan
```

### 3. Review Plan

Terraform will show:
- Resources to be added
- Resources to be modified
- Resources to be destroyed

### 4. Apply Configuration

```bash
terraform apply dev.tfplan
```

### 5. Verify

```bash
terraform show
ssh admin@device-ip "show running-config | include hostname"
```

## State Management

### Local State (Development)

```hcl
terraform {
  backend "local" {
    path = "terraform.tfstate"
  }
}
```

### Remote State (Production)

```hcl
terraform {
  backend "s3" {
    bucket = "network-terraform-state-prod"
    key    = "cisco/core-routers.tfstate"
    region = "eu-central-1"
    dynamodb_table = "terraform-locks"
    encrypt = true
  }
}
```

## Security Best Practices

### Secrets Management

1. **Environment Variables**: Never commit credentials
   ```bash
   export TF_VAR_cisco_password="secret"
   export FORTIOS_TOKEN="token"
   ```

2. **Vault Integration**:
   ```hcl
   data "vault_generic_secret" "cisco_creds" {
     path = "secret/network/cisco"
   }
   ```

3. **AWS Secrets Manager**:
   ```hcl
   data "aws_secretsmanager_secret_version" "cisco" {
     secret_id = "cisco-credentials"
   }
   ```

### State Encryption

- Enable S3 bucket encryption (SSE-S3 or SSE-KMS)
- Use DynamoDB for state locking
- Never commit .tfstate files to git

## Module Usage Examples

### Core Router (Cisco IOS)

```hcl
module "core_router" {
  source = "./modules/router"

  hostname      = "core-rtr-01"
  device_type   = "cisco_ios"
  management_ip = "192.168.1.10"
  domain_name   = "dc1.example.com"

  interfaces = [
    { name = "GigabitEthernet0/0", description = "Uplink to ISP", address = "10.0.0.1/30" },
    { name = "GigabitEthernet0/1", description = "Core distribution", address = "10.0.1.1/30" },
  ]

  routing = {
    bgp_asn       = 65001
    bgp_neighbors = ["10.0.0.2"]
    static_routes = [
      { destination = "0.0.0.0/0", next_hop = "10.0.0.2" }
    ]
  }

  ntp_servers   = ["192.168.100.1", "192.168.100.2"]
  dns_servers   = ["1.1.1.1", "8.8.8.8"]
  syslog_server = "192.168.100.50"
}
```

### Distribution Switch (Cisco Nexus)

```hcl
module "dist_switch" {
  source = "./modules/switch"

  hostname  = "dist-sw-01"
  switch_type = "layer3"

  vlans = [10, 20, 30, 99]
  vlan_names = {
    10 = "DATA"
    20 = "VOICE"
    30 = "WIFI"
    99 = "MGMT"
  }

  trunk_ports = ["Ethernet1/1", "Ethernet1/2"]

  access_ports = {
    "Ethernet1/10" = 10
    "Ethernet1/11" = 20
    "Ethernet1/12" = 30
  }

  spanning_tree = {
    mode = "mstp"
    mst_instances = { "0" = 0 }
  }
}
```

### Edge Firewall (Juniper SRX)

```hcl
module "edge_firewall" {
  source = "./modules/firewall"

  hostname      = "fw-edge-01"
  firewall_type = "juniper_srx"

  security_zones = [
    { name = "trust", interfaces = ["ge-0/0/1.0"] },
    { name = "untrust", interfaces = ["ge-0/0/0.0"] },
    { name = "dmz", interfaces = ["ge-0/0/2.0"] },
  ]

  security_policies = [
    {
      name        = "trust-to-untrust"
      from_zone   = "trust"
      to_zone     = "untrust"
      source_addr = ["any"]
      dest_addr   = ["any"]
      application = ["any"]
      action      = "permit"
    },
    {
      name        = "dmz-to-trust"
      from_zone   = "dmz"
      to_zone     = "trust"
      source_addr = ["10.200.0.0/24"]
      dest_addr   = ["192.168.100.0/24"]
      application = ["ssh", "https"]
      action      = "permit"
    }
  ]

  nat_policies = [
    {
      name            = "internal-to-external"
      nat_type        = "source"
      from_zone       = "trust"
      to_zone         = "untrust"
      original_addr   = "192.168.100.0/24"
      translated_addr = "203.0.113.10/32"
    }
  ]
}
```

## Drift Detection

Detect manual changes outside Terraform:

```bash
# Plan will show drift
terraform plan -var-file="environments/prod/terraform.tfvars"

# Import existing resources
terraform import module.core_router.juniper_device.192.168.1.10 192.168.1.10
```

## Testing

### Validate Configurations

```bash
# Check syntax
terraform validate

# Format files
terraform fmt -recursive

# Validate provider plugins
terraform providers schema -json
```

### Pre-commit Hooks

Add to `.pre-commit-config.yaml`:

```yaml
repos:
  - repo: https://github.com/antonbabenko/pre-commit-terraform
    rev: v1.83.0
    hooks:
      - id: terraform_fmt
      - id: terraform_validate
      - id: terraform_docs
```

## Troubleshooting

### Common Issues

1. **Provider Authentication Failed**
   - Check environment variables
   - Verify API token validity
   - Check network connectivity to device

2. **State Lock**
   - Wait for other operations to complete
   - Force unlock (only if safe): `terraform force-unlock <lock-id>`

3. **Diff Detection Issues**
   - Run `terraform refresh` to sync state
   - Check for resource import needs

## Author

**Yasin Kilic** — Network Specialist & Data Center Engineer