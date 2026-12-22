variable "common_name" {
  type = string
}

variable "github_oidc_subject_prefix" {
  type = string
}

variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "create_account_resources" {
  type = bool
}

variable "partition" {
  type = string
}

variable "account_id" {
  type = string
}

variable "frontend_bucket_arn" {
  type = string
}

variable "cloudfront_arn" {
  type = string
}

variable "instance_arn" {
  type = string
}

variable "deployment_script_path" {
  type = string
}

variable "enable_codepipeline" {
  type = bool
}

variable "common_tags" {
  type = map(string)
}

variable "github_repository" {
  type = string
}

variable "github_branch" {
  type = string
}

variable "frontend_bucket" {
  type = string
}

variable "cloudfront_id" {
  type = string
}

variable "ec2_role_name" {
  type = string
}
