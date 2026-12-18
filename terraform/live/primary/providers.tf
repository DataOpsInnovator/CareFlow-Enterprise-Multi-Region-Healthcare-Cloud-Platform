terraform {
  required_version = ">= 1.9.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.62" }
  }
}
provider "aws" {
  region = var.aws_region
  default_tags {
    tags = var.tags
  }
}

# The replication destination is managed in the secondary regional state.
provider "aws" {
  alias  = "replica"
  region = "us-west-2"
  default_tags {
    tags = var.tags
  }
}

variable "aws_region" {
  type = string
}
