module "networking" {
  source = "./modules/networking"

  common_name          = local.common_name
  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
}

module "security_groups" {
  source = "./modules/security_groups"

  common_name      = local.common_name
  vpc_id           = module.networking.vpc_id
  ssh_allowed_cidr = var.ssh_allowed_cidr
}

module "compute" {
  source              = "./modules/compute"
  common_tags         = local.common_tags
  common_name         = local.common_name
  project_name        = var.project_name
  environment         = local.environment
  aws_region          = var.aws_region
  ssh_public_key_path = var.ssh_public_key_path

  ami_owner_id        = var.ami_owner_id
  ami_name_filter     = var.ami_name_filter
  ami_id              = var.ami_id
  instance_type       = var.instance_type
  root_volume_size_gb = var.root_volume_size_gb

  public_subnet_id      = module.networking.public_subnet_ids[0]
  ec2_security_group_id = module.security_groups.ec2_security_group_id
  instance_profile_name = module.iam.instance_profile_name

  log_group_names = module.monitoring.log_group_names

  depends_on = [
    module.networking
  ]
}

module "database" {
  source = "./modules/database"

  common_name           = local.common_name
  private_subnet_ids    = module.networking.private_subnet_ids
  rds_security_group_id = module.security_groups.rds_security_group_id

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

module "frontend" {
  source = "./modules/frontend"

  common_name        = local.common_name
  common_tags        = local.common_tags
  account_id         = data.aws_caller_identity.current.account_id
  backend_origin_dns = module.compute.eip_public_dns
}

module "iam" {
  source = "./modules/iam"

  common_name  = local.common_name
  environment  = local.environment
  aws_region   = var.aws_region
  project_name = var.project_name

  partition  = data.aws_partition.current.partition
  account_id = data.aws_caller_identity.current.account_id

  db_secret_arn      = module.configuration.db_secret_arn
  app_secret_arn     = module.configuration.app_secret_arn
  ecr_repository_arn = module.ecr.repository_arn
}

module "ecr" {
  source = "./modules/ecr"

  common_name = local.common_name
}

module "configuration" {
  source = "./modules/configuration"

  common_name          = local.common_name
  project_name         = var.project_name
  environment          = local.environment
  secret_recovery_days = var.secret_recovery_days

  db_username = var.db_username
  db_password = module.database.db_password
  db_endpoint = module.database.db_endpoint
  db_port     = module.database.db_port
  db_name     = var.db_name

  app_parameters = var.app_parameters
}

module "github_actions" {
  source = "./modules/github_actions"

  github_oidc_subject_prefix = var.github_oidc_subject_prefix
  common_name                = local.common_name
  project_name               = var.project_name
  environment                = local.environment
  aws_region                 = var.aws_region
  create_account_resources   = var.create_account_resources

  partition  = data.aws_partition.current.partition
  account_id = data.aws_caller_identity.current.account_id

  ecr_repository_arn  = module.ecr.repository_arn
  ecr_repository_url  = module.ecr.repository_url
  frontend_bucket_arn = module.frontend.frontend_bucket_arn
  cloudfront_arn      = module.frontend.cloudfront_arn
  instance_arn        = module.compute.instance_arn

  deployment_script_path = "${path.module}/../scripts/deploy-container.sh"
}

module "monitoring" {
  source = "./modules/monitoring"

  common_name  = local.common_name
  project_name = var.project_name
  environment  = local.environment
  aws_region   = var.aws_region

  account_id = data.aws_caller_identity.current.account_id
  partition  = data.aws_partition.current.partition

  instance_id   = module.compute.instance_id
  db_identifier = module.database.db_identifier

  alert_email                   = var.alert_email
  monitoring_log_retention_days = var.monitoring_log_retention_days
}

module "security" {
  source = "./modules/security"

  providers = {
    aws               = aws
    aws.global_events = aws.global_events
  }

  project_name             = var.project_name
  aws_region               = var.aws_region
  account_id               = data.aws_caller_identity.current.account_id
  create_account_resources = var.create_account_resources

  alerts_topic_arn = module.monitoring.alerts_topic_arn
}

module "cost_management" {
  source = "./modules/cost_management"

  project_name             = var.project_name
  account_id               = data.aws_caller_identity.current.account_id
  create_account_resources = var.create_account_resources

  monthly_budget_amount = var.monthly_budget_amount
  alerts_topic_arn      = module.monitoring.alerts_topic_arn
}