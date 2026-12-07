resource "aws_cloudwatch_log_group" "alarm_events" {
  name              = "/aws/events/${local.common_name}-alarm-state"
  retention_in_days = var.monitoring_log_retention_days
}

resource "aws_cloudwatch_event_rule" "alarm_state" {
  name        = "${local.common_name}-alarm-state"
  description = "Record application monitoring alarm state changes."

  event_pattern = jsonencode({
    source        = ["aws.cloudwatch"]
    "detail-type" = ["CloudWatch Alarm State Change"]

    resources = [
      aws_cloudwatch_metric_alarm.ec2_cpu.arn,
      aws_cloudwatch_metric_alarm.ec2_memory.arn,
      aws_cloudwatch_metric_alarm.nginx_5xx.arn
    ]

    detail = {
      state = {
        value = ["ALARM", "OK", "INSUFFICIENT_DATA"]
      }
    }
  })
}

resource "aws_cloudwatch_log_resource_policy" "alarm_events" {
  policy_name = "${local.common_name}-eventbridge-logs"

  policy_document = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Principal = {
        Service = ["events.amazonaws.com", "delivery.logs.amazonaws.com"]
      }

      Action = [
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ]

      Resource = "${aws_cloudwatch_log_group.alarm_events.arn}:*"
    }]
  })
}

resource "aws_cloudwatch_event_target" "alarm_logs" {
  rule      = aws_cloudwatch_event_rule.alarm_state.name
  target_id = "AlarmStateLogs"
  arn       = aws_cloudwatch_log_group.alarm_events.arn

  depends_on = [
    aws_cloudwatch_log_resource_policy.alarm_events
  ]
}