terraform {
  required_version = ">= 1.9.0, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.62"
    }
  }
}

# AWS PROVIDER
provider "aws" {
  region = var.aws_region
}

# LOCAL VALUES
locals {
  name = "${var.project_name}-${var.environment}"

  tags = {
    Project            = var.project_name
    Environment        = var.environment
    ManagedBy          = "terraform"
    DataClassification = "synthetic-healthcare"
  }
}

# CUSTOMER-MANAGED KMS KEY
module "kms" {
  source       = "../../modules/kms"
  name         = local.name
  description  = "KMS encryption key for ${local.name}"
  multi_region = false
  tags = merge(local.tags, {
    Name = "${local.name}-kms"
  })
}

# VIRTUAL PRIVATE CLOUD
module "vpc" {
  source = "../../modules/vpc"
  name   = local.name
  cidr   = var.vpc_cidr
  azs    = var.availability_zones
  private_subnets = [
    for i, az in var.availability_zones :
    cidrsubnet(var.vpc_cidr, 4, i)
  ]
  public_subnets = [
    for i, az in var.availability_zones :
    cidrsubnet(var.vpc_cidr, 4, i + 4)
  ]
  database_subnets = [
    for i, az in var.availability_zones :
    cidrsubnet(var.vpc_cidr, 4, i + 8)
  ]

  # Customer-managed encryption for VPC Flow Logs
  kms_key_arn = module.kms.key_arn
  tags        = local.tags
}