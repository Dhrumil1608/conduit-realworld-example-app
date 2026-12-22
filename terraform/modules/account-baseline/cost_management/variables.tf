variable "project_name" {
  description = "Project name used for the AWS budget"
  type        = string
}

variable "account_id" {
  description = "AWS account ID for cost monitoring"
  type        = string
}

variable "create_account_resources" {
  description = "Enable shared account-level cost resources"
  type        = bool
}

variable "monthly_budget_amount" {
  description = "Monthly AWS budget amount in USD"
  type        = number
}

variable "alerts_topic_arn" {
  description = "SNS topic ARN for AWS budget notifications"
  type        = string
}