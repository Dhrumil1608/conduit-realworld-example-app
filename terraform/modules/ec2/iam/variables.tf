variable "common_name" {
  description = "Common resource naming prefix"
  type        = string
}

variable "environment" {
  description = "Current deployment environment"
  type        = string
}

variable "aws_region" {
  description = "AWS deployment region"
  type        = string
}

variable "project_name" {
  description = "Application project name"
  type        = string
}

variable "partition" {
  description = "AWS partition"
  type        = string
}

variable "account_id" {
  description = "AWS account identifier"
  type        = string
}

variable "db_secret_arn" {
  description = "Database Secrets Manager secret ARN"
  type        = string
}

variable "app_secret_arn" {
  description = "Application Secrets Manager secret ARN"
  type        = string
}

variable "ecr_repository_arn" {
  description = "Backend ECR repository ARN"
  type        = string
}