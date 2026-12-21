module "vpc" {
  source = "./modules/vpc"

  common_name                    = local.common_name
  vpc_cidr                       = var.vpc_cidr
  availability_zones             = var.availability_zones
  public_subnet_cidrs            = var.public_subnet_cidrs
  private_subnet_cidrs           = var.private_subnet_cidrs
  ssh_allowed_cidr               = var.ssh_allowed_cidr
  enable_dev_resources           = terraform.workspace == "dev" && var.environment == "dev"
  aws_region                     = var.aws_region
  enable_secretsmanager_endpoint = var.enable_secretsmanager_interface_endpoint
}

module "ec2" {
  source = "./modules/ec2"

  common_tags           = local.common_tags
  common_name           = local.common_name
  project_name          = var.project_name
  environment           = local.environment
  aws_region            = var.aws_region
  ssh_public_key_path   = var.ssh_public_key_path
  ami_owner_id          = var.ami_owner_id
  ami_name_filter       = var.ami_name_filter
  ami_id                = var.ami_id
  instance_type         = var.instance_type
  root_volume_size_gb   = var.root_volume_size_gb
  public_subnet_id      = module.vpc.public_subnet_ids[0]
  ec2_security_group_id = module.vpc.ec2_security_group_id
  log_group_names       = module.monitoring.log_group_names
  partition             = data.aws_partition.current.partition
  account_id            = data.aws_caller_identity.current.account_id
  db_secret_arn         = module.rds.db_secret_arn
  app_secret_arn        = module.rds.app_secret_arn
  ecr_repository_arn    = module.cicd.repository_arn
  enable_dev_resources  = terraform.workspace == "dev" && var.environment == "dev"
  aws_partition         = data.aws_partition.current.partition
  db_identifier         = module.rds.db_identifier

  depends_on = [module.vpc]
}

module "rds" {
  source = "./modules/rds"

  common_name              = local.common_name
  private_subnet_ids       = module.vpc.private_subnet_ids
  rds_security_group_id    = module.vpc.rds_security_group_id
  db_engine_version        = var.db_engine_version
  db_parameter_family      = var.db_parameter_family
  db_instance_class        = var.db_instance_class
  db_allocated_storage_gb  = var.db_allocated_storage_gb
  db_name                  = var.db_name
  db_username              = var.db_username
  db_backup_retention_days = var.db_backup_retention_days
  db_deletion_protection   = var.db_deletion_protection
  db_skip_final_snapshot   = var.db_skip_final_snapshot
  project_name             = var.project_name
  environment              = local.environment
  secret_recovery_days     = var.secret_recovery_days
  app_parameters           = var.app_parameters
}

module "cicd" {
  source = "./modules/cicd"

  common_name                = local.common_name
  github_oidc_subject_prefix = var.github_oidc_subject_prefix
  project_name               = var.project_name
  environment                = local.environment
  aws_region                 = var.aws_region
  create_account_resources   = var.create_account_resources
  partition                  = data.aws_partition.current.partition
  account_id                 = data.aws_caller_identity.current.account_id
  frontend_bucket_arn        = module.s3_cloudfront.frontend_bucket_arn
  cloudfront_arn             = module.s3_cloudfront.cloudfront_arn
  instance_arn               = module.ec2.instance_arn
  deployment_script_path     = "${path.module}/../scripts/deploy-container.sh"
  enable_codepipeline        = var.enable_codepipeline
  common_tags                = local.common_tags
  github_repository          = var.github_repository
  github_branch              = var.github_branch
  frontend_bucket            = module.s3_cloudfront.frontend_bucket
  cloudfront_id              = module.s3_cloudfront.cloudfront_id
  ec2_role_name              = module.ec2.role_name
}

module "account_baseline" {
  source = "./modules/account-baseline"

  providers = {
    aws               = aws
    aws.global_events = aws.global_events
  }

  project_name             = var.project_name
  aws_region               = var.aws_region
  account_id               = data.aws_caller_identity.current.account_id
  create_account_resources = var.create_account_resources
  alerts_topic_arn         = module.monitoring.alerts_topic_arn
  monthly_budget_amount    = var.monthly_budget_amount
}

module "s3_cloudfront" {
  source = "./modules/s3-cloudfront"

  common_name        = local.common_name
  common_tags        = local.common_tags
  account_id         = data.aws_caller_identity.current.account_id
  backend_origin_dns = module.ec2.eip_public_dns
}

module "monitoring" {
  source = "./modules/monitoring"

  common_name  = local.common_name
  project_name = var.project_name
  environment  = local.environment
  aws_region   = var.aws_region

  account_id = data.aws_caller_identity.current.account_id
  partition  = data.aws_partition.current.partition

  instance_id   = module.ec2.instance_id
  db_identifier = module.rds.db_identifier

  alert_email                   = var.alert_email
  monitoring_log_retention_days = var.monitoring_log_retention_days
}
