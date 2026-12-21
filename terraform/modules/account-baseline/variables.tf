variable "project_name" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "account_id" {
  type = string
}

variable "create_account_resources" {
  type = bool
}

variable "alerts_topic_arn" {
  type = string
}

variable "monthly_budget_amount" {
  type = number
}
