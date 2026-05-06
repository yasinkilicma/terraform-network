# Example: Juniper SRX Firewall

terraform {
  required_version = ">= 1.5"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
  }
}

provider "local" {}

module "juniper_srx" {
  source = "../../modules/firewall"

  hostname      = "fw-srx-01"
  firewall_type = "juniper_srx"

  security_zones = [
    {
      name        = "trust"
      interfaces  = ["ge-0/0/1.0"]
      description = "Internal network"
    },
    {
      name        = "untrust"
      interfaces  = ["ge-0/0/0.0"]
      description = "External network"
    },
    {
      name        = "dmz"
      interfaces  = ["ge-0/0/2.0"]
      description = "DMZ segment"
    }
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
      application = ["junos-ssh", "junos-https"]
      action      = "permit"
    },
    {
      name        = "block-malicious"
      from_zone   = "untrust"
      to_zone     = "trust"
      source_addr = ["203.0.113.0/24"]
      dest_addr   = ["any"]
      application = ["any"]
      action      = "deny"
    }
  ]

  nat_policies = [
    {
      name            = "source-nat-outbound"
      nat_type        = "source"
      from_zone       = "trust"
      to_zone         = "untrust"
      original_addr   = "192.168.100.0/24"
      translated_addr = "203.0.113.10"
    },
    {
      name            = "dest-nat-webserver"
      nat_type        = "destination"
      from_zone       = "untrust"
      to_zone         = "dmz"
      original_addr   = "203.0.113.20"
      translated_addr = "10.200.0.10"
      destination_port = 80
    }
  ]

  ips_enabled = true
  av_enabled  = false
}

output "firewall_name" {
  value = module.juniper_srx.firewall_name
}

output "policy_count" {
  value = module.juniper_srx.policy_count
}