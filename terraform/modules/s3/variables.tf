variable "name" {
  type = string
}
variable "kms_key_arn" {
  type = string
}
variable "object_lock" {
  type    = bool
  default = false
}
variable "tags" {
  type    = map(string)
  default = {}
}
variable "access_log_bucket_name" {
  description = "Existing same-region S3 bucket that receives server access logs"
  type        = string
  nullable    = false
}

variable "replica_bucket_arn" {
  description = "ARN of the destination bucket for cross-region replication"
  type        = string
  default     = null
}

variable "replica_kms_key_arn" {
  description = "ARN of the destination bucket's replica KMS key"
  type        = string
  default     = null
}

variable "source_kms_key_arn" {
  description = "ARN of the source bucket's KMS key"
  type        = string
  default     = null
}