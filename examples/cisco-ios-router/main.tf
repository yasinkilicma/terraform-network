# Example: Cisco IOS Router

```hcl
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

module "cisco_ios_router" {
  source = "../../modules/router"

  hostname      = "core-rtr-01"
  device_type   = "cisco_ios"
  management_ip = "192.168.1.10"
  domain_name   = "dc1.lab.local"

  interfaces = [
    {
      name        = "GigabitEthernet0/0"
      description = "Uplink to WAN"
      address     = "203.0.113.1/30"
    },
    {
      name        = "GigabitEthernet0/1"
      description = "Distribution switch"
      address     = "10.0.1.1/30"
    },
    {
      name        = "GigabitEthernet0/2"
      description = "Management"
      address     = "192.168.1.10/28"
    }
  ]

  routing = {
    bgp_asn       = 65001
    bgp_neighbors = ["203.0.113.2"]
    static_routes = [
      { destination = "0.0.0.0/0", next_hop = "203.0.113.2" }
    ]
  }

  ntp_servers    = ["192.168.100.1", "192.168.100.2"]
  dns_servers    = ["1.1.1.1", "8.8.8.8"]
  syslog_server  = "192.168.100.50"
  snmp_community = "public"
}

output "router_config" {
  value = module.cisco_ios_router.config_file
}
```

Run with:
```bash
cd examples/cisco-ios-router
terraform init
terraform plan
terraform apply
```