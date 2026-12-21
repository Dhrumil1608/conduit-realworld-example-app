variable "common_name" {
  description = "Common resource naming prefix"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnets for the RDS subnet group"
  type        = list(string)
}

variable "rds_security_group_id" {
  description = "Security group assigned to PostgreSQL"
  type        = string
}

variable "db_engine_version" {
  description = "PostgreSQL engine version"
  type        = string
}

variable "db_parameter_family" {
  description = "PostgreSQL parameter group family"
  type        = string
}

variable "db_instance_class" {
  description = "RDS database instance class"
  type        = string
}

variable "db_allocated_storage_gb" {
  description = "Database allocated storage in GiB"
  type        = number
}

variable "db_name" {
  description = "PostgreSQL database name"
  type        = string
}

variable "db_username" {
  description = "PostgreSQL master username"
  type        = string
}

variable "db_backup_retention_days" {
  description = "Database backup retention period in days"
  type        = number
}

variable "db_deletion_protection" {
  description = "Enable RDS deletion protection"
  type        = bool
}

variable "db_skip_final_snapshot" {
  description = "Skip final snapshot when deleting the database"
  type        = bool
}