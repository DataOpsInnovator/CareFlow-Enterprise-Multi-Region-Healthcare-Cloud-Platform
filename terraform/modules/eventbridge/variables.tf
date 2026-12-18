variable "name" {
  type = string
}

variable "target_queue_arn" {
  type = string
}

variable "target_queue_url" {
  type = string
}

variable "clinical_bucket_name" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
