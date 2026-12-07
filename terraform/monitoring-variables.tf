variable "alert_email" {
  description = "Email address for monitoring and security alerts."
  type        = string

  validation {
    condition     = can(regex("^[^@ ]+@[^@ ]+\\.[^@ ]+$", var.alert_email))
    error_message = "Provide a valid alert email address."
  }
}

variable "monitoring_log_retention_days" {
  description = "Retention period for application monitoring logs."
  type        = number
  default     = 14
}

variable "create_account_resources" {
  description = "Create shared account-level security and cost resources."
  type        = bool
  default     = false
}

variable "monthly_budget_amount" {
  description = "Monthly AWS cost budget in USD."
  type        = number
  default     = 5
}