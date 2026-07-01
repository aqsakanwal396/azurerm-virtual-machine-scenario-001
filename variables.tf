variable "vms" {
  description = "Virtual machines map of objects."
  type = map(object({
    name                    = string
    location                = string
    size                    = string
    os_type                 = string
    vnet_address_space      = list(string)
    subnet_address_prefixes = list(string)
  }))
}
