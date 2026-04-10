variable "ami_id" {
  type = string
}

variable "instance_type" {
  type    = string
  default = "t2.micro"
}

variable "subnet_id" {
  type = string
}

variable "security_group_ids" {
  type = list(string)
}

variable "instance_name" {
  type = string
}

variable "key_name" {
  description = "Name of the AWS key pair (created using ssh-keygen and imported)"
  type        = string
}

variable "root_block_device" {
  description = "Configuration for root volume"
  type = object({
    volume_size = number
    volume_type = string
    delete_on_termination = optional(bool, true)
  })
  default = {
    volume_size = 8
    volume_type = "gp3"
  }
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "environment" {
  type = string
}

variable "project_name" {
  type = string
}
