variable "common_name" {
  description = "Common resource naming prefix"
  type        = string
}

variable "project_name" {
  description = "Project name for custom CloudWatch metrics"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "aws_region" {
  description = "AWS region for dashboard metrics"
  type        = string
}

variable "account_id" {
  description = "AWS account ID"
  type        = string
}

variable "partition" {
  description = "AWS partition"
  type        = string
}

variable "instance_id" {
  description = "EC2 instance ID for monitoring metrics"
  type        = string
}

variable "db_identifier" {
  description = "RDS database identifier"
  type        = string
}

variable "alert_email" {
  description = "Email destination for monitoring alerts"
  type        = string
}

variable "monitoring_log_retention_days" {
  description = "CloudWatch log retention period in days"
  type        = number
}