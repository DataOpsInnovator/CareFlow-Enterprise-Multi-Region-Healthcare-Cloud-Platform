module "vpc" {
  source = "git::https://github.com/terraform-aws-modules/terraform-aws-vpc.git?ref=6b147b1ef0e83c74402b984a5c8e55f95c88cf36"

  # VPC configuration
  name             = var.name
  cidr             = var.cidr
  azs              = var.azs
  private_subnets  = var.private_subnets
  public_subnets   = var.public_subnets
  database_subnets = var.database_subnets

  # Highly available NAT Gateway configuration
  enable_nat_gateway     = true
  single_nat_gateway     = false
  one_nat_gateway_per_az = true

  # DNS configuration
  enable_dns_hostnames = true
  enable_dns_support   = true

  # Prevent automatic public IPv4 assignment
  map_public_ip_on_launch = false

  # Database subnet isolation or  Isolated database subnet configuration
  create_database_subnet_group           = true
  create_database_subnet_route_table     = true
  create_database_internet_gateway_route = false
  create_database_nat_gateway_route      = false

  # VPC Flow Logs configuration
  # CKV_AWS_158 - Customer-managed KMS encryption
  enable_flow_log                      = true
  flow_log_traffic_type                = "ALL"
  flow_log_destination_type            = "cloud-watch-logs"
  flow_log_max_aggregation_interval    = 60
  create_flow_log_cloudwatch_log_group = true
  create_flow_log_cloudwatch_iam_role  = true

  flow_log_cloudwatch_log_group_retention_in_days = 365
  flow_log_cloudwatch_log_group_kms_key_id        = var.kms_key_arn
  flow_log_cloudwatch_log_group_name_prefix       = "/aws/vpc-flow-log/"
  flow_log_cloudwatch_log_group_name_suffix       = var.name

  # Restrict the default VPC security group
  manage_default_security_group  = true
  default_security_group_ingress = []
  default_security_group_egress  = []

  # EKS load balancer subnet discovery
  public_subnet_tags = {
    "kubernetes.io/role/elb" = "1"
  }

  private_subnet_tags = {
    "kubernetes.io/role/internal-elb" = "1"
  }

  # Database classification
  database_subnet_tags = {
    NetworkTier = "isolated-database"
  }

  tags = var.tags
}
