variable "vpc_id" {
  type = string
}

variable "ingress_ports" {
  type    = list(number)
  default = [22, 80, 443]
}

variable "environment" {
  type = string
}

variable "project_name" {
  type = string
}
