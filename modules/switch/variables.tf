variable "switch_type" {
  description = "Switch type: layer2 or layer3"
  type        = string
  default     = "layer3"
}

variable "vlans" {
  description = "List of VLANs to create"
  type        = list(number)
  default     = []
}

variable "vlan_names" {
  description = "Map of VLAN ID to name"
  type        = map(string)
  default     = {}
}

variable "trunk_ports" {
  description = "List of trunk port names"
  type        = list(string)
  default     = []
}

variable "access_ports" {
  description = "Map of access port to VLAN"
  type        = map(number)
  default     = {}
}

variable "port_channels" {
  description = "Port channel configurations"
  type = list(object({
    id       = number
    members  = list(string)
    mode     = string # active, passive, on
  }))
  default = []
}

variable "spanning_tree" {
  description = "Spanning tree configuration"
  type = object({
    mode = string # mstp, rapid_pvst
    mst_instances = optional(map(number))
  })
  default = {
    mode = "rapid_pvst"
  }
}

variable "management_vlan" {
  description = "Management VLAN ID"
  type        = number
  default     = 99
}

variable "qos_enabled" {
  description = "Enable QoS"
  type        = bool
  default     = false
}