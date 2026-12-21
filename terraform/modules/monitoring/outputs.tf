output "log_group_names" {
  description = "Application log group names used by EC2 bootstrap"

  value = {
    for key, group in aws_cloudwatch_log_group.monitoring :
    key => group.name
  }
}

output "alerts_topic_arn" {
  description = "SNS alerts topic ARN for monitoring, security and budgets"
  value       = aws_sns_topic.alerts.arn

  depends_on = [
    aws_sns_topic_policy.alerts
  ]
}

output "dashboard_name" {
  description = "CloudWatch monitoring dashboard name"
  value       = aws_cloudwatch_dashboard.main.dashboard_name
}

output "alarm_events_log_group_name" {
  description = "CloudWatch log group for alarm state changes"
  value       = aws_cloudwatch_log_group.alarm_events.name
}