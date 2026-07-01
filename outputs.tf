output "vm_details" {
  description = "A map of virtual machine details"
  value = {
    for k, v in module.vm : k => {
      vm_name             = v.vm_name
      vm_location         = v.vm_location
      vm_id               = v.vm_id
      private_ip_address  = v.private_ip_address
      nic_id              = v.nic_id
      resource_group_name = v.resource_group_name
      key_vault_name      = v.key_vault_name
    }
  }
}