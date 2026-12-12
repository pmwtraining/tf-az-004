variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "vm_name" { type = string }
variable "vm_size" { type = string }
variable "admin_username" { type = string }
variable "ssh_public_key" {
  type      = string
  sensitive = true
}
variable "subnet_id" { type = string }
variable "network_security_group_name" { type = string }
variable "delegate_source_ip" { type = string }
variable "tags" {
  type    = map(string)
  default = {}
}