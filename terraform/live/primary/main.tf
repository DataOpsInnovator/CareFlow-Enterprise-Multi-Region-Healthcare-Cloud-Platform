locals {
  name = "careflow-${var.environment}-${var.region_short}"
  tags = merge(var.tags, { Project = "careflow", Environment = var.environment, ManagedBy = "terraform", DataClassification = "synthetic-healthcare" })
}
module "kms" {
  source       = "../../modules/kms"
  name         = "${local.name}-data"
  multi_region = true
  tags         = local.tags
}
module "vpc" {
  source           = "../../modules/vpc"
  name             = local.name
  cidr             = var.vpc_cidr
  azs              = var.azs
  private_subnets  = var.private_subnets
  public_subnets   = var.public_subnets
  database_subnets = var.database_subnets
  kms_key_arn      = module.kms.key_arn
  tags             = local.tags
}
module "eks" {
  source         = "../../modules/eks"
  name           = local.name
  vpc_id         = module.vpc.vpc_id
  subnet_ids     = module.vpc.private_subnets
  kms_key_arn    = module.kms.key_arn
  access_entries = var.eks_access_entries
  tags           = local.tags
}
module "aurora" {
  source                   = "../../modules/aurora"
  name                     = "${local.name}-db"
  vpc_id                   = module.vpc.vpc_id
  client_security_group_id = module.eks.node_security_group_id
  db_subnet_group_name     = module.vpc.database_subnet_group
  kms_key_arn              = module.kms.key_arn
  parameter_group_family   = "aurora-postgresql16"
  tags                     = local.tags
}
module "clinical_data" {
  source                 = "../../modules/s3"
  name                   = var.clinical_data_bucket
  kms_key_arn            = module.kms.key_arn
  access_log_bucket_name = var.access_log_bucket_name
  object_lock            = true
  replica_bucket_arn     = data.aws_s3_bucket.clinical_data_replica.arn
  replica_kms_key_arn    = var.replica_kms_key_arn
  source_kms_key_arn     = module.kms.key_arn
  tags                   = local.tags
}
module "clinical_queue" {
  source      = "../../modules/sqs"
  name        = "${local.name}-clinical-events"
  kms_key_arn = module.kms.key_arn
  tags        = local.tags
}
module "event_bus" {
  source           = "../../modules/eventbridge"
  name             = "${local.name}-events"
  target_queue_arn = module.clinical_queue.queue_arn
  tags             = local.tags
}

# The destination bucket and its KMS key are managed in the secondary region.
data "aws_s3_bucket" "clinical_data_replica" {
  provider = aws.replica
  bucket   = var.replica_clinical_data_bucket
}

module "patient_api_ecr" {
  source      = "../../modules/ecr"
  name        = "careflow/patient-api"
  kms_key_arn = module.kms.key_arn
  tags        = local.tags
}
module "worker_ecr" {
  source      = "../../modules/ecr"
  name        = "careflow/event-worker"
  kms_key_arn = module.kms.key_arn
  tags        = local.tags
}
