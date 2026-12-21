variable "enable_codepipeline" {
  description = "Enable legacy AWS CI/CD pipelines for comparison"
  type        = bool
  default     = false
}

module "legacy_pipeline" {
  count  = var.enable_codepipeline ? 1 : 0
  source = "./modules/legacy_pipeline"

  common_name  = local.common_name
  common_tags  = local.common_tags
  environment  = local.environment
  project_name = var.project_name
  aws_region   = var.aws_region

  github_repository = var.github_repository
  github_branch     = var.github_branch

  frontend_bucket     = module.frontend.frontend_bucket
  frontend_bucket_arn = module.frontend.frontend_bucket_arn
  cloudfront_id       = module.frontend.cloudfront_id
  cloudfront_arn      = module.frontend.cloudfront_arn
  ec2_role_name       = module.iam.role_name
}