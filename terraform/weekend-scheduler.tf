# Weekend cost optimization for the development environment only.

module "weekend_scheduler" {
  source = "./modules/weekend_scheduler"

  count = terraform.workspace == "dev" && var.environment == "dev" ? 1 : 0

  common_name   = local.common_name
  account_id    = data.aws_caller_identity.current.account_id
  aws_partition = data.aws_partition.current.partition
  aws_region    = var.aws_region

  instance_id   = module.compute.instance_id
  instance_arn  = module.compute.instance_arn
  db_identifier = module.database.db_identifier
}