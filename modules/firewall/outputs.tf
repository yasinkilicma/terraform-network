output "firewall_name" {
  description = "Firewall hostname"
  value      = var.hostname
}

output "zone_count" {
  description = "Number of security zones"
  value      = length(var.security_zones)
}

output "policy_count" {
  description = "Number of security policies"
  value      = length(var.security_policies)
}

output "nat_policy_count" {
  description = "Number of NAT policies"
  value      = length(var.nat_policies)
}