variable "project_name" {
  type    = string
  default = "terraweek"
}

variable "vpc_cidr" {
  type = string
}

variable "subnet_cidr" {
  type = string
}

variable "instance_type" {
  type = string
}

variable "ingress_ports" {
  type    = list(number)
  default = [22, 80]
}

variable "key_name" {
  description = "EC2 key pair name for SSH access"
  type        = string
}

variable "root_block_device" {
  description = "Root volume configuration for EC2"
  type = object({
    volume_size = number
    volume_type = string
  })
}
