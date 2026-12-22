module "security" {
  source = "./security"

  providers = {
    aws               = aws
    aws.global_events = aws.global_events
  }

  project_name             = var.project_name
  aws_region               = var.aws_region
  account_id               = var.account_id
  create_account_resources = var.create_account_resources

  alerts_topic_arn = var.alerts_topic_arn
}

module "cost_management" {
  source = "./cost_management"

  project_name             = var.project_name
  account_id               = var.account_id
  create_account_resources = var.create_account_resources

  monthly_budget_amount = var.monthly_budget_amount
  alerts_topic_arn      = var.alerts_topic_arn
}
