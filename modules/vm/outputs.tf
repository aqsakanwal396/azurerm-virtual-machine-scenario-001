output "vm_name" {
  description = "The name of the virtual machine"
  value = var.os_type == "windows"? azurerm_windows_virtual_machine.windows[0].name : azurerm_linux_virtual_machine.linux[0].name
}
output "vm_location" {
  description = "The location of the virtual machine"
  value = var.os_type == "windows"? azurerm_windows_virtual_machine.windows[0].location : azurerm_linux_virtual_machine.linux[0].location
}
output "vm_id" {
  description = "The ID of the virtual machine"
  value = var.os_type == "windows"? azurerm_windows_virtual_machine.windows[0].id : azurerm_linux_virtual_machine.linux[0].id
}
output "private_ip_address" {
  description = "The private IP address of the virtual machine"
  value = azurerm_network_interface.nic.private_ip_address
}
output"nic_id" {
  description = "The ID of the network interface"
  value = azurerm_network_interface.nic.id
}
output "resource_group_name" {
  description = "The name of the resource group"
  value = module.rg.resource_group_name
}
output "key_vault_name" {
  description = "The name of the key vault"
  value = module.kv.key_vault_name
}


