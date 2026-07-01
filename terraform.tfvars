vms = {
  vm1 = {
    name                    = "vm-1"
    location                = "eastus"
    size                    = "Standard_DS1_v2"
    os_type                 = "windows"
    vnet_address_space      = ["10.0.0.0/16"]
    subnet_address_prefixes = ["10.0.1.0/24"]

  }
  vm2 = {
    name                    = "vm-2"
    location                = "westus"
    size                    = "Standard_DS1_v2"
    os_type                 = "linux"
    vnet_address_space      = ["10.1.0.0/16"]
    subnet_address_prefixes = ["10.1.1.0/24"]
  }
  vm3 = {
    name                    = "vm-3"
    location                = "centralus"
    size                    = "Standard_DS1_v2"
    os_type                 = "windows"
    vnet_address_space      = ["10.2.0.0/16"]
    subnet_address_prefixes = ["10.2.1.0/24"]
  }
}
