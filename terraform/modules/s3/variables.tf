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