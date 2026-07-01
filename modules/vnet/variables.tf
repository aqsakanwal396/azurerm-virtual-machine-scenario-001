variable "resource_group_name" {
  type        = string
  description = "Name of the Resource Group where the VNet will be created"
}
variable "name" {
  type        = string
  description = "Name of the Virtual Network"
}
variable "location" {
  type        = string
  description = "Location of the Virtual Network"
}
variable "address_space" {
  type        = list(string)
  description = "Address space for the Virtual Network"
}

variable "subnet_name" {
  type        = string
  description = "Name of the first subnet"
}
variable "address_prefixes" {
  type        = list(string)
  description = "Address prefixes for the first subnet"
}
