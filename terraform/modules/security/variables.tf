variable "project_name" {
  description = "Project name for account-level security resources"
  type        = string
}

variable "account_id" {
  description = "AWS account ID"
  type        = string
}

variable "aws_region" {
  description = "Primary AWS region"
  type        = string
}

variable "create_account_resources" {
  description = "Control creation of shared account-level security resources"
  type        = bool
}

variable "alerts_topic_arn" {
  description = "SNS topic ARN for security notifications"
  type        = string
}