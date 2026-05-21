variable "name" { type = string }
variable "location" { type = string }
variable "resource_group_name" { type = string }
variable "zone" { type = string }
variable "subnet_id" { type = string }

variable "enable_nsg_association" {
  type    = bool
  default = true
}

variable "network_security_group_id" {
  type    = string
  default = null
}

variable "private_ip_address_allocation" { type = string }
variable "size" { type = string }
variable "admin_username" { type = string }
variable "admin_password" { type = string }
variable "custom_data_base64" { type = string }
