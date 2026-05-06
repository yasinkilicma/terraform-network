variable "firewall_type" {
  description = "Firewall vendor: juniper_srx, fortinet_fortios, cisco_asa"
  type        = string
}

variable "security_zones" {
  description = "Security zones to create"
  type = list(object({
    name        = string
    interfaces  = list(string)
    description = optional(string)
  }))
  default = []
}

variable "security_policies" {
  description = "Security policies"
  type = list(object({
    name          = string
    from_zone     = string
    to_zone       = string
    source_addr   = list(string)
    dest_addr     = list(string)
    application   = list(string)
    action        = string # permit, deny, reject
    schedule      = optional(string)
    log_session   = optional(bool, true)
  }))
  default = []
}

variable "nat_policies" {
  description = "NAT policies"
  type = list(object({
    name         = string
    nat_type     = string # source, destination, static
    from_zone    = optional(string)
    to_zone      = optional(string)
    original_addr = string
    translated_addr = string
    destination_port = optional(number)
  }))
  default = []
}

variable "ips_enabled" {
  description = "Enable Intrusion Prevention System"
  type        = bool
  default     = false
}

variable "av_enabled" {
  description = "Enable Anti-Virus scanning"
  type        = bool
  default     = false
}