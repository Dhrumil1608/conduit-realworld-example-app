variable "common_name" {
  description = "Common resource naming prefix"
  type        = string
}

variable "common_tags" {
  description = "Common resource tags"
  type        = map(string)
}

variable "account_id" {
  description = "AWS account ID used for globally unique bucket naming"
  type        = string
}

variable "backend_origin_dns" {
  description = "Public DNS of the existing EC2 Elastic IP"
  type        = string
}