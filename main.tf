terraform {
  required_version = ">= 1.17.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {
    bucket       = "tf-upgrade-demo-state-sunilp1986"
    key          = "modern/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true
    encrypt      = true
  }
}

provider "aws" {
  region = var.region
}

locals {
  environment = "demo"
  tags = {
    environment = local.environment
    demo        = "terraform-upgrade"
  }
}

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# Existing blue instance, owned by the legacy repo. Looked up by tag.
data "aws_instance" "blue" {
  filter {
    name   = "tag:Name"
    values = ["${var.app_name}-blue"]
  }

  filter {
    name   = "instance-state-name"
    values = ["running"]
  }
}

# --- Adopt the shared security group (state-only, no recreate) ---
module "sg" {
  source = "git::https://github.com/sunilp1986/terraform-aws-demo-web.git//modules/security-group?ref=v2.0.0"

  name        = var.app_name
  vpc_id      = data.aws_vpc.default.id
  environment = local.environment
  tags        = { demo = "terraform-upgrade" }
}

import {
  to = module.sg.aws_security_group.this
  id = var.security_group_id
}

# --- New green instance ---
module "web_green" {
  source = "git::https://github.com/sunilp1986/terraform-aws-demo-web.git//modules/instance?ref=v2.0.0"

  name                   = var.app_name
  environment            = local.environment
  color                  = "green"
  app_version            = "2.0"
  terraform_label        = "1.17"
  subnet_id              = sort(data.aws_subnets.default.ids)[0]
  vpc_security_group_ids = [module.sg.id]
  imdsv2_required        = true
  tags                   = { demo = "terraform-upgrade" }
}

# --- Adopt the Elastic IP and its association ---
resource "aws_eip" "web" {
  domain = "vpc"
  tags   = merge(local.tags, { Name = "${var.app_name}-eip" })
}

import {
  to = aws_eip.web
  id = var.eip_allocation_id
}

# Cutover: change active_color from "blue" to "green" and apply.
resource "aws_eip_association" "web" {
  allocation_id       = aws_eip.web.id
  instance_id         = var.active_color == "green" ? module.web_green.id : data.aws_instance.blue.id
  allow_reassociation = true

  # The imported association reports allow_reassociation as null, which would
  # force a replacement (and drop the EIP from blue) on adoption.
  lifecycle {
    ignore_changes = [allow_reassociation]
  }
}

import {
  to = aws_eip_association.web
  id = var.eip_association_id
}
