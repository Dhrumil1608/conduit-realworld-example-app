module "compute" {
  source              = "./compute"
  common_tags         = var.common_tags
  common_name         = var.common_name
  project_name        = var.project_name
  environment         = var.environment
  aws_region          = var.aws_region
  ssh_public_key_path = var.ssh_public_key_path

  ami_owner_id        = var.ami_owner_id
  ami_name_filter     = var.ami_name_filter
  ami_id              = var.ami_id
  instance_type       = var.instance_type
  root_volume_size_gb = var.root_volume_size_gb

  public_subnet_id      = var.public_subnet_id
  ec2_security_group_id = var.ec2_security_group_id
  instance_profile_name = module.iam.instance_profile_name

  log_group_names = var.log_group_names
}

module "iam" {
  source = "./iam"

  common_name  = var.common_name
  environment  = var.environment
  aws_region   = var.aws_region
  project_name = var.project_name

  partition  = var.partition
  account_id = var.account_id

  db_secret_arn      = var.db_secret_arn
  app_secret_arn     = var.app_secret_arn
  ecr_repository_arn = var.ecr_repository_arn
}

module "weekend_scheduler" {
  source = "./weekend_scheduler"

  count = (var.enable_dev_resources || var.environment == "prod") ? 1 : 0

  common_name   = var.common_name
  account_id    = var.account_id
  aws_partition = var.aws_partition
  aws_region    = var.aws_region
  environment   = var.environment
  instance_id   = module.compute.instance_id
  instance_arn  = module.compute.instance_arn
  db_identifier = var.db_identifier
}
