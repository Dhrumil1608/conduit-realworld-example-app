resource "aws_cloudwatch_log_metric_filter" "access_denied" {
  count = var.create_account_resources ? 1 : 0

  name           = "${var.project_name}-access-denied"
  log_group_name = aws_cloudwatch_log_group.cloudtrail[0].name

  pattern = "{ ($.errorCode = \"*AccessDenied*\") || ($.errorCode = \"*UnauthorizedOperation*\") }"

  metric_transformation {
    name          = "AccessDeniedCount"
    namespace     = "${var.project_name}/Security"
    value         = "1"
    default_value = 0
    unit          = "Count"
  }
}

resource "aws_cloudwatch_metric_alarm" "access_denied" {
  count = var.create_account_resources ? 1 : 0

  alarm_name          = "${var.project_name}-access-denied-high"
  alarm_description   = "More than ten unauthorized API operations in five minutes."
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  threshold           = 10
  period              = 300
  statistic           = "Sum"

  namespace   = "${var.project_name}/Security"
  metric_name = "AccessDeniedCount"

  alarm_actions      = [module.monitoring.alerts_topic_arn]
  ok_actions         = [module.monitoring.alerts_topic_arn]
  treat_missing_data = "notBreaching"

  depends_on = [
    aws_cloudwatch_log_metric_filter.access_denied
  ]
}