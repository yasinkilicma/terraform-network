terraform {
  required_version = ">= 1.5"

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
  }
}

provider "local" {
  # Local provider for file generation
}

# ============================================
# CISCO PROVIDER (Terraform Cisco Provider)
# ============================================
terraform {
  required_providers {
    cisco = {
      source  = "netascode/cisco"
      version = "~> 0.2.0"
    }
  }
}

# ============================================
# JUNIPER PROVIDER
# ============================================
# Juniper Junos provider via NSO or direct NETCONF
# Note: Requires junos-terraform provider setup
# https://github.com/jeremmfr/junos

# ============================================
# FORTINET PROVIDER
# ============================================
# FortiOS provider via Terraform
# https://registry.terraform.io/providers/fortinetdev/fortios

variable "device_credentials" {
  description = "Device authentication credentials"
  type = map(object({
    username = string
    password = string
  }))
  default = {
    cisco = {
      username = "admin"
      password = "" # Set via environment variable
    }
    juniper = {
      username = "admin"
      password = ""
    }
  }
}

variable "ntp_servers" {
  description = "NTP servers for network devices"
  type        = list(string)
  default     = ["192.168.100.1", "192.168.100.2"]
}

variable "dns_servers" {
  description = "DNS servers for network devices"
  type        = list(string)
  default     = ["1.1.1.1", "8.8.8.8"]
}

variable "syslog_server" {
  description = "Syslog server IP"
  type        = string
  default     = "192.168.100.50"
}