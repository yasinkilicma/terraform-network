variable "device_type" {
  description = "Device type: cisco_ios, cisco_nxos, juniper_junos, fortinet"
  type        = string
}

variable "hostname" {
  description = "Device hostname"
  type        = string
}

variable "management_ip" {
  description = "Management interface IP address"
  type        = string
}

variable "domain_name" {
  description = "Domain name for the device"
  type        = string
  default     = "lab.local"
}

variable "interfaces" {
  description = "List of interfaces to configure"
  type = list(object({
    name         = string
    description  = string
    address      = optional(string)
    vlan         = optional(number)
    enabled      = optional(bool, true)
  }))
  default = []
}

variable "routing" {
  description = "Routing configuration"
  type = object({
    bgp_asn       = optional(number)
    bgp_neighbors = optional(list(string))
    ospf_area     = optional(string)
    static_routes = optional(list(object({
      destination = string
      next_hop    = string
    })))
  })
  default = {}
}

variable "ntp_servers" {
  description = "NTP servers"
  type        = list(string)
  default     = ["192.168.100.1"]
}

variable "dns_servers" {
  description = "DNS servers"
  type        = list(string)
  default     = ["1.1.1.1"]
}

variable "syslog_server" {
  description = "Syslog server IP"
  type        = string
  default     = ""
}

variable "snmp_community" {
  description = "SNMP community string"
  type        = string
  default     = "public"
  sensitive   = true
}

variable "enable_password" {
  description = "Enable password (hashed)"
  type        = string
  default     = ""
  sensitive   = true
}