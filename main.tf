data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical (Ubuntu)

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# -------------------------
# VPC MODULE
# -------------------------
module "vpc" {
  source = "./modules/vpc"

  cidr               = var.vpc_cidr
  public_subnet_cidr = var.subnet_cidr

  environment  = local.environment
  project_name = var.project_name
}

# -------------------------
# SECURITY GROUP MODULE
# -------------------------
module "security_group" {
  source = "./modules/security-group"

  vpc_id        = module.vpc.vpc_id
  ingress_ports = var.ingress_ports

  environment  = local.environment
  project_name = var.project_name
}

# -------------------------
# EC2 INSTANCE MODULE
# -------------------------
module "ec2" {
  source = "./modules/ec2-instance"

  ami_id             = data.aws_ami.ubuntu.id
  instance_type      = var.instance_type
  subnet_id          = module.vpc.subnet_id
  security_group_ids = [module.security_group.sg_id]
  key_name = var.key_name
  root_block_device = {
    volume_size = var.root_block_device.volume_size
    volume_type = var.root_block_device.volume_type
  }
  tags = local.common_tags
  environment  = local.environment
  project_name = var.project_name
  instance_name = "${local.name_prefix}-server"
}
