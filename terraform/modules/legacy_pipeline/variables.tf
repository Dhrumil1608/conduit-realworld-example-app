data "aws_caller_identity" "current" {}

variable "common_name" {
  type = string
}

variable "common_tags" {
  type = map(string)
}

variable "environment" {
  type = string
}

variable "project_name" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "frontend_bucket" {
  type = string
}

variable "frontend_bucket_arn" {
  type = string
}

variable "cloudfront_id" {
  type = string
}

variable "cloudfront_arn" {
  type = string
}

variable "ec2_role_name" {
  type = string
}

locals {
  common_name = var.common_name
  common_tags = var.common_tags
  environment = var.environment
}