variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "client_security_group_id" {
  description = "Security group authorized to connect to Aurora PostgreSQL"
  type        = string
  nullable    = false
}

variable "db_subnet_group_name" {
  type = string
}

variable "kms_key_arn" {
  type = string
}

variable "database_name" {
  type    = string
  default = "careflow"
}

variable "master_username" {
  type    = string
  default = "platformadmin"
}

variable "instance_class" {
  type    = string
  default = "db.r7g.large"
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "parameter_group_family" {
  description = "Approved Aurora PostgreSQL major version family"
  type        = string
  default     = "aurora-postgresql16"

  validation {
    condition     = var.parameter_group_family == "aurora-postgresql16"
    error_message = "Only the approved aurora-postgresql16 parameter group family is allowed."
  }
}