module "vm" {
  source   = "./modules/vm"
  for_each = var.vms

  name                    = each.value.name
  location                = each.value.location
  size                    = each.value.size
  os_type                 = each.value.os_type
  vnet_address_space      = each.value.vnet_address_space
  subnet_address_prefixes = each.value.subnet_address_prefixes
}
