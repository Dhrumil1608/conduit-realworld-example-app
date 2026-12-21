variable "common_name" {
  description = "Common resource naming prefix"
  type        = string
}

variable "account_id" {
  description = "AWS account ID"
  type        = string
}

variable "aws_partition" {
  description = "AWS partition"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "instance_id" {
  description = "Development EC2 instance ID"
  type        = string
}

variable "instance_arn" {
  description = "Development EC2 instance ARN"
  type        = string
}

variable "db_identifier" {
  description = "Development RDS database identifier"
  type        = string
}