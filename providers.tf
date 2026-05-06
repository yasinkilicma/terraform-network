# ============================================
# PROVIDER CONFIGURATIONS
# ============================================

# Cisco DNA Center Provider
provider "cisco" {
  # Configure via environment variables or tfvars
  # Cisco DNA Center credentials
  # hostname = var.dnac_hostname
  # username = var.dnac_username
  # password = var.dnac_password
}

# Juniper Junos Provider
provider "junos" {
  # For direct Junos devices via NETCONF
  # user     = "admin"
  # password = "password"
  # host     = "192.168.1.1"
}

# ============================================
# VARIABLES
# ============================================

variable "dnac_hostname" {
  description = "Cisco DNA Center hostname"
  type        = string
  default     = "dnac.example.local"
}

variable "dnac_username" {
  description = "Cisco DNA Center username"
  type        = string
  default     = "admin"
}

variable "dnac_password" {
  description = "Cisco DNA Center password"
  type        = string
  default     = ""
  sensitive   = true
}

variable "junos_hosts" {
  description = "Juniper Junos devices"
  type = map(object({
    hostname = string
    ip       = string
  }))
  default = {}
}

variable "fortios_hostname" {
  description = "FortiGate hostname"
  type        = string
  default     = ""
}

variable "fortios_token" {
  description = "FortiGate API token"
  type        = string
  default     = ""
  sensitive   = true
}

variable "environment" {
  description = "Environment: dev, staging, prod"
  type        = string
  default     = "dev"
}