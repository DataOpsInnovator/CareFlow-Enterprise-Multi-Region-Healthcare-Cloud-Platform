variable "environment" {
  type    = string
  default = "prod"
}
variable "region_short" {
  type = string
}
variable "vpc_cidr" {
  type = string
}
variable "azs" {
  type = list(string)
}
variable "private_subnets" {
  type = list(string)
}
variable "public_subnets" {
  type = list(string)
}
variable "database_subnets" {
  type = list(string)
}
variable "clinical_data_bucket" {
  type = string
}
variable "replica_clinical_data_bucket" {
  description = "Existing clinical-data bucket managed by the secondary us-west-2 Terraform state"
  type        = string
}
variable "replica_kms_key_arn" {
  description = "KMS key ARN used by the secondary clinical-data bucket"
  type        = string
}
variable "eks_access_entries" {
  type    = any
  default = {}
}
variable "tags" {
  type    = map(string)
  default = {}
}
variable "access_log_bucket_name" {
  description = "Existing regional S3 access-log destination bucket"
  type        = string
  nullable    = false
}
