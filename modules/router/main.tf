# Router Module
# Configures Cisco IOS/IOS-XE and Juniper Junos routers

terraform {
  required_version = ">= 1.5"
}

# ============================================
# CISCO IOS ROUTER CONFIGURATION
# ============================================

resource "local_file" "cisco_router_config" {
  count    = var.device_type == "cisco_ios" ? 1 : 0
  filename = "${path.module}/configs/${var.hostname}.cfg"
  content  = templatefile("${path.module}/templates/cisco_router.cfg.tpl", {
    hostname       = var.hostname
    domain_name    = var.domain_name
    interfaces     = var.interfaces
    routing        = var.routing
    ntp_servers    = var.ntp_servers
    dns_servers    = var.dns_servers
    syslog_server  = var.syslog_server
  })
}

# ============================================
# JUNIPER JUNOS ROUTER CONFIGURATION
# ============================================

resource "local_file" "juniper_router_config" {
  count    = var.device_type == "juniper_junos" ? 1 : 0
  filename = "${path.module}/configs/${var.hostname}.conf"
  content  = templatefile("${path.module}/templates/juniper_router.conf.tpl", {
    hostname      = var.hostname
    domain_name   = var.domain_name
    interfaces    = var.interfaces
    routing       = var.routing
    ntp_servers   = var.ntp_servers
    dns_servers   = var.dns_servers
    syslog_server = var.syslog_server
  })
}

# ============================================
# OUTPUTS
# ============================================

output "hostname" {
  description = "Device hostname"
  value      = var.hostname
}

output "management_ip" {
  description = "Management IP address"
  value      = var.management_ip
}

output "device_type" {
  description = "Device type"
  value      = var.device_type
}

output "config_file" {
  description = "Path to generated config file"
  value       = var.device_type == "cisco_ios" ? local_file.cisco_router_config[0].filename : local_file.juniper_router_config[0].filename
}