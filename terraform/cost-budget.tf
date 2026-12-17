resource "aws_budgets_budget" "monthly" {
  count = var.create_account_resources ? 1 : 0

  account_id   = data.aws_caller_identity.current.account_id
  name         = "${var.project_name}-monthly-budget"
  budget_type  = "COST"
  limit_amount = tostring(var.monthly_budget_amount)
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  cost_types {
    include_credit = false
  }

  notification {
    comparison_operator       = "GREATER_THAN"
    threshold                 = 80
    threshold_type            = "PERCENTAGE"
    notification_type         = "ACTUAL"
    subscriber_sns_topic_arns = [module.monitoring.alerts_topic_arn]
  }
}