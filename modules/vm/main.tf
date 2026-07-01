module "rg" {
  source = "../resourcegroup"

  name     = "rg-${var.name}"
  location = var.location
}

module "vnet" {
  source = "../vnet"

  name                = "vnet-${var.name}"
  location            = var.location
  address_space       = var.vnet_address_space
  resource_group_name = module.rg.resource_group_name
  subnet_name         = "subnet-${var.name}"
  address_prefixes    = var.subnet_address_prefixes
}

resource "random_string" "key_vault_unique_name" {
  length  = 5
  special = false
}

module "kv" {
  source = "../keyvault"

  name                = "kv-${var.name}-${random_string.key_vault_unique_name.result}"
  location            = var.location
  resource_group_name = module.rg.resource_group_name
}
resource "time_sleep" "wait_for_rbac"{
  depends_on = [module.kv]
  create_duration = "30s"
}

resource "azurerm_network_interface" "nic" {
  name                = "${var.name}-nic"
  location            = var.location
  resource_group_name = module.rg.resource_group_name

  ip_configuration {
    name                          = var.ip_configuration.name
    subnet_id                     = module.vnet.subnet_id
    private_ip_address_allocation = var.ip_configuration.private_ip_address_allocation
  }
}

resource "random_password" "vm_password" {
  length  = 16
  special = true
}

resource "azurerm_key_vault_secret" "vm_password" {
  name         = "${var.name}-admin-password"
  value        = random_password.vm_password.result
  key_vault_id = module.kv.key_vault_id

  depends_on   = [time_sleep.wait_for_rbac]
}

resource "azurerm_linux_virtual_machine" "linux" {
  count = var.os_type == "linux" ? 1 : 0

  name                            = var.name
  location                        = var.location
  resource_group_name             = module.rg.resource_group_name
  network_interface_ids           = [azurerm_network_interface.nic.id]
  size                            = var.size
  admin_username                  = var.admin_username
  admin_password                  = random_password.vm_password.result
  disable_password_authentication = false

  os_disk {
    caching              = var.os_disk.caching
    storage_account_type = var.os_disk.storage_account_type
  }

  source_image_reference {
    publisher = var.linux_image.publisher
    offer     = var.linux_image.offer
    sku       = var.linux_image.sku
    version   = var.linux_image.version
  }
  depends_on = [module.kv]
}


resource "azurerm_windows_virtual_machine" "windows" {
  count = var.os_type == "windows" ? 1 : 0


  name                  = var.name
  location              = var.location
  resource_group_name   = module.rg.resource_group_name
  network_interface_ids = [azurerm_network_interface.nic.id]
  size                  = var.size

  admin_username = var.admin_username
  admin_password = random_password.vm_password.result

  os_disk {
    caching              = var.os_disk.caching
    storage_account_type = var.os_disk.storage_account_type
  }
  source_image_reference {
    publisher = var.windows_image.publisher
    offer     = var.windows_image.offer
    sku       = var.windows_image.sku
    version   = var.windows_image.version
  }
  
  depends_on = [module.kv]

}
