module "ecr" {
  source = "./ecr"

  common_name = var.common_name
}

module "github_actions" {
  source = "./github_actions"

  github_oidc_subject_prefix = var.github_oidc_subject_prefix
  common_name                = var.common_name
  project_name               = var.project_name
  environment                = var.environment
  aws_region                 = var.aws_region
  create_account_resources   = var.create_account_resources

  partition  = var.partition
  account_id = var.account_id

  ecr_repository_arn  = module.ecr.repository_arn
  ecr_repository_url  = module.ecr.repository_url
  frontend_bucket_arn = var.frontend_bucket_arn
  cloudfront_arn      = var.cloudfront_arn
  instance_arn        = var.instance_arn

  deployment_script_path = var.deployment_script_path
}

module "legacy_pipeline" {
  count  = var.enable_codepipeline ? 1 : 0
  source = "./legacy_pipeline"

  common_name  = var.common_name
  common_tags  = var.common_tags
  environment  = var.environment
  project_name = var.project_name
  aws_region   = var.aws_region

  github_repository = var.github_repository
  github_branch     = var.github_branch

  frontend_bucket     = var.frontend_bucket
  frontend_bucket_arn = var.frontend_bucket_arn
  cloudfront_id       = var.cloudfront_id
  cloudfront_arn      = var.cloudfront_arn
  ec2_role_name       = var.ec2_role_name
}
