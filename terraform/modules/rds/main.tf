module "database" {
  source = "./database"

  common_name           = var.common_name
  private_subnet_ids    = var.private_subnet_ids
  rds_security_group_id = var.rds_security_group_id

  db_engine_version       = var.db_engine_version
  db_parameter_family     = var.db_parameter_family
  db_instance_class       = var.db_instance_class
  db_allocated_storage_gb = var.db_allocated_storage_gb

  db_name     = var.db_name
  db_username = var.db_username

  db_backup_retention_days = var.db_backup_retention_days
  db_deletion_protection   = var.db_deletion_protection
  db_skip_final_snapshot   = var.db_skip_final_snapshot
}

module "configuration" {
  source = "./configuration"

  common_name          = var.common_name
  project_name         = var.project_name
  environment          = var.environment
  secret_recovery_days = var.secret_recovery_days

  db_username = var.db_username
  db_password = module.database.db_password
  db_endpoint = module.database.db_endpoint
  db_port     = module.database.db_port
  db_name     = var.db_name

  app_parameters = var.app_parameters
}
