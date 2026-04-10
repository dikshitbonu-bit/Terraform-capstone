# Terraform Capstone: Multi-Environment AWS Infrastructure

This project demonstrates a production-style Terraform setup for provisioning and managing multi-environment AWS infrastructure using a single codebase.

It uses:

* Terraform workspaces for environment isolation (dev, staging, prod)
* Custom modules for VPC, Security Group, and EC2
* Environment-specific configurations via tfvars
* Dynamic Ubuntu AMI lookup
* Consistent tagging and naming conventions

The result is three fully isolated environments managed from one Terraform project.

---

# Architecture Overview

Each environment provisions:

* A dedicated VPC with a public subnet
* Internet Gateway and route table
* Security group with configurable ingress rules
* EC2 instance (Ubuntu) with SSH access

---

# Project Structure

```
terraform-capstone/
│
├── main.tf
├── variables.tf
├── outputs.tf
├── providers.tf
├── locals.tf
│
├── dev.tfvars
├── staging.tfvars
├── prod.tfvars
│
├── modules/
│   ├── vpc/
│   ├── security-group/
│   └── ec2-instance/
│
└── .gitignore
```

---

# Prerequisites

Ensure the following are installed:

* Terraform
* AWS CLI
* Git

---

# Step 1: Configure AWS

```bash
aws configure
```

Provide your AWS credentials and region (for example: ap-south-1).

---

# Step 2: Create and Import SSH Key Pair

Generate the key pair locally:

```bash
ssh-keygen -t rsa -b 4096 -f capstone-key
```

This creates:

* capstone-key (private key)
* capstone-key.pub (public key)

Import the public key into AWS:

```bash
aws ec2 import-key-pair \
  --key-name capstone-key \
  --public-key-material fileb://capstone-key.pub \
  --region ap-south-1
```

Set correct permissions:

```bash
chmod 400 capstone-key
```

---

# Step 3: Configure Environment Variables

Each environment uses its own tfvars file.

## dev.tfvars

```hcl
vpc_cidr      = "10.0.0.0/16"
subnet_cidr   = "10.0.1.0/24"
instance_type = "t2.micro"

key_name = "capstone-key"

root_block_device = {
  volume_size = 8
  volume_type = "gp3"
}

ingress_ports = [22, 80]
```

---

## staging.tfvars

```hcl
vpc_cidr      = "10.1.0.0/16"
subnet_cidr   = "10.1.1.0/24"
instance_type = "t2.small"

key_name = "capstone-key"

root_block_device = {
  volume_size = 10
  volume_type = "gp3"
}

ingress_ports = [22, 80, 443]
```

---

## prod.tfvars

```hcl
vpc_cidr      = "10.2.0.0/16"
subnet_cidr   = "10.2.1.0/24"
instance_type = "t3.small"

key_name = "capstone-key"

root_block_device = {
  volume_size = 20
  volume_type = "gp3"
}

ingress_ports = [80, 443]
```

---

# Step 4: Initialize Terraform

```bash
terraform init
```

---

# Step 5: Create Workspaces

```bash
terraform workspace new dev
terraform workspace new staging
terraform workspace new prod
```

---

# Step 6: Deploy Infrastructure

## Deploy Dev

```bash
terraform workspace select dev
terraform plan -var-file="dev.tfvars"
terraform apply -var-file="dev.tfvars"
```

---

## Deploy Staging

```bash
terraform workspace select staging
terraform plan -var-file="staging.tfvars"
terraform apply -var-file="staging.tfvars"
```

---

## Deploy Prod

```bash
terraform workspace select prod
terraform plan -var-file="prod.tfvars"
terraform apply -var-file="prod.tfvars"
```

---

# Step 7: Verify Outputs

```bash
terraform output
```

Each workspace will show its own outputs (such as instance public IP).

---

# Step 8: SSH into Instance

```bash
ssh -i capstone-key ubuntu@<public-ip>
```

---

# Step 9: Destroy Infrastructure

Destroy resources in reverse order:

```bash
terraform workspace select prod
terraform destroy -var-file="prod.tfvars"

terraform workspace select staging
terraform destroy -var-file="staging.tfvars"

terraform workspace select dev
terraform destroy -var-file="dev.tfvars"
```

---

# Key Concepts Demonstrated

* Multi-environment infrastructure using workspaces
* Modular Terraform design
* Environment-specific configurations with tfvars
* Dynamic AMI selection
* Infrastructure isolation per workspace
* Consistent tagging and naming

---

# Notes

* Ensure the key pair exists in the same region as your resources
* Do not commit private keys or Terraform state files
* Each workspace maintains its own state

---

# Outcome

A single Terraform codebase that provisions and manages dev, staging, and production environments independently, following real-world infrastructure practices.

