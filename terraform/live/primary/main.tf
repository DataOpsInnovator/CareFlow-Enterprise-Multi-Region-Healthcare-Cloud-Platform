locals {
  name = "careflow-${var.environment}-${var.region_short}"
  tags = merge(var.tags, {
    Project            = "careflow"
    Environment        = var.environment
    ManagedBy          = "terraform"
    DataClassification = "synthetic-healthcare"
  })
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
  source               = "../../modules/eventbridge"
  name                 = "${local.name}-events"
  target_queue_arn     = module.clinical_queue.queue_arn
  target_queue_url     = module.clinical_queue.queue_url
  clinical_bucket_name = module.clinical_data.bucket_name
  tags                 = local.tags
}

# The destination bucket and its KMS key are created by the secondary
# regional state. This state owns only the source-side replication role/rule.
data "aws_s3_bucket" "clinical_data_replica" {
  provider = aws.replica
  bucket   = var.replica_clinical_data_bucket
}

data "aws_iam_policy_document" "s3_replication_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["s3.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "s3_replication" {
  name               = "${local.name}-s3-replication"
  assume_role_policy = data.aws_iam_policy_document.s3_replication_assume_role.json
  tags               = local.tags
}

data "aws_iam_policy_document" "s3_replication" {
  statement {
    sid       = "ReadSourceBucketConfiguration"
    effect    = "Allow"
    actions   = ["s3:GetReplicationConfiguration", "s3:ListBucket"]
    resources = [module.clinical_data.bucket_arn]
  }

  statement {
    sid    = "ReadSourceObjectVersions"
    effect = "Allow"
    actions = [
      "s3:GetObjectVersionForReplication",
      "s3:GetObjectVersionAcl",
      "s3:GetObjectVersionTagging",
      "s3:GetObjectRetention",
      "s3:GetObjectLegalHold"
    ]
    resources = ["${module.clinical_data.bucket_arn}/*"]
  }

  statement {
    sid    = "WriteReplicaObjects"
    effect = "Allow"
    actions = [
      "s3:ReplicateObject",
      "s3:ReplicateDelete",
      "s3:ReplicateTags",
      "s3:PutObjectRetention",
      "s3:PutObjectLegalHold"
    ]
    resources = ["${data.aws_s3_bucket.clinical_data_replica.arn}/*"]
  }

  statement {
    sid       = "DecryptSourceObjects"
    effect    = "Allow"
    actions   = ["kms:Decrypt"]
    resources = [module.kms.key_arn]
  }

  statement {
    sid       = "EncryptReplicaObjects"
    effect    = "Allow"
    actions   = ["kms:Encrypt", "kms:GenerateDataKey"]
    resources = [var.replica_kms_key_arn]
  }
}

resource "aws_iam_role_policy" "s3_replication" {
  name   = "${local.name}-s3-replication"
  role   = aws_iam_role.s3_replication.id
  policy = data.aws_iam_policy_document.s3_replication.json
}

resource "aws_s3_bucket_replication_configuration" "clinical_data" {
  bucket = module.clinical_data.bucket_name
  role   = aws_iam_role.s3_replication.arn

  rule {
    id       = "replicate-clinical-data-to-us-west-2"
    priority = 1
    status   = "Enabled"

    filter {}

    delete_marker_replication {
      status = "Disabled"
    }

    source_selection_criteria {
      sse_kms_encrypted_objects {
        status = "Enabled"
      }
    }

    destination {
      bucket        = data.aws_s3_bucket.clinical_data_replica.arn
      storage_class = "STANDARD"

      encryption_configuration {
        replica_kms_key_id = var.replica_kms_key_arn
      }
    }
  }

  depends_on = [
    aws_iam_role_policy.s3_replication,
    module.clinical_data
  ]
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
