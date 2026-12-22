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

variable "secret_recovery_days" {
  description = "Secrets Manager recovery window in days"
  type        = number
}

variable "db_username" {
  description = "PostgreSQL database username"
  type        = string
}

variable "db_password" {
  description = "Existing PostgreSQL database password"
  type        = string
  sensitive   = true
}

variable "db_endpoint" {
  description = "PostgreSQL database endpoint"
  type        = string
}

variable "db_port" {
  description = "PostgreSQL database port"
  type        = number
}

variable "db_name" {
  description = "PostgreSQL database name"
  type        = string
}

variable "app_parameters" {
  description = "Environment-specific application configuration"
  type        = map(string)
}