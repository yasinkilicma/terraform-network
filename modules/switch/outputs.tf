output "hostname" {
  description = "Switch hostname"
  value      = var.hostname
}

output "vlan_count" {
  description = "Number of VLANs configured"
  value      = length(var.vlans)
}

output "access_port_count" {
  description = "Number of access ports configured"
  value      = length(var.access_ports)
}

output "trunk_port_count" {
  description = "Number of trunk ports configured"
  value      = length(var.trunk_ports)
}