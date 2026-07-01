variable "ip_configuration" {
  description = "Ip configuration block for NIC, name is the config label, private_ip_address_allocation is either Dynamic or Static"
  type = object({
    name                          = string
    private_ip_address_allocation = string
  })

  default = {
    name                          = "internal"
    private_ip_address_allocation = "Dynamic"
  }
}
variable "name" {
  type        = string
  description = "Name of the VM"
}
variable "location" {
  type        = string
  description = "Location of the VM"
}
variable "size" {
  type        = string
  description = "Size of the VM (e.g., Standard_DS1_v2)"
}
variable "os_type" {
  type        = string
  description = "Operating system type for the VM"
}

variable "vnet_address_space" {
  type        = list(string)
  description = "vnet_address_space used by vm"
}

variable "subnet_address_prefixes" {
  type        = list(string)
  description = "subnet address prefixes used by vm"

}
variable "admin_username" {
  description = "Admin username for the VM"
  type        = string

  default = "azureuser"
}
variable "os_disk" {
  description = "OS disk configuration for the VM, caching = 'ReadWrite' or 'ReadOnly', storage_account_type = 'Standard_LRS' or 'Premium_LRS'."
  type = object({
    caching              = string
    storage_account_type = string
  })
  default = {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }
}

variable "linux_image" {
  description = "linux image configuration for the VM"
  type = object({
    publisher = string
    offer     = string
    sku       = string
    version   = string
  })
  default = {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
}
variable "windows_image" {
  description = "Windows image configuration for the VM"
  type = object({
    publisher = string
    offer     = string
    sku       = string
    version   = string
  })

  default = {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2019-Datacenter"
    version   = "latest"
  }
}

