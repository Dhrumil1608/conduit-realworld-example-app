variable "common_name" {
  description = "Common resource naming prefix"
  type        = string
}

variable "project_name" {
  description = "Application project name"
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

variable "partition" {
  description = "AWS partition"
  type        = string
}

variable "account_id" {
  description = "AWS account identifier"
  type        = string
}

variable "create_account_resources" {
  description = "Whether this workspace manages account-level resources"
  type        = bool
}

variable "ecr_repository_arn" {
  description = "Backend ECR repository ARN"
  type        = string
}

variable "ecr_repository_url" {
  description = "Backend ECR repository URL"
  type        = string
}

variable "frontend_bucket_arn" {
  description = "Frontend S3 bucket ARN"
  type        = string
}

variable "cloudfront_arn" {
  description = "Frontend CloudFront distribution ARN"
  type        = string
}

variable "instance_arn" {
  description = "Application EC2 instance ARN"
  type        = string
}

variable "deployment_script_path" {
  description = "Path to the backend container deployment script"
  type        = string
}

variable "github_oidc_subject_prefix" {
  description = "Exact GitHub repository identity permitted to assume the deployment role"
  type        = string
}