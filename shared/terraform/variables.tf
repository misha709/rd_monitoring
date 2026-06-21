variable "subscription_id" {
  type = string
}

variable "project_name" {
  type    = string
  default = "demo"
}

variable "location" {
  type    = string
  default = "westeurope"
}

variable "vm_size" {
  type    = string
  default = "Standard_B1s"
}

variable "admin_username" {
  type    = string
  default = "azureuser"
}

variable "ssh_public_key_path" {
  type    = string
  default = "~/.ssh/id_rsa.pub"
}

variable "allowed_ssh_ip" {
  type        = string
  description = "Your public IP in CIDR format, for example 1.2.3.4/32"
}

variable "allowed_ports_ip" {
  type        = string
  description = "IP in CIDR format allowed to access Grafana, Prometheus, and Exporters, for example 1.2.3.4/32"
}