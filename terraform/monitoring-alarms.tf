resource "aws_cloudwatch_metric_alarm" "ec2_cpu" {
  alarm_name          = "${local.common_name}-cpu-high"
  alarm_description   = "EC2 CPU utilization exceeds 80 percent."
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  threshold           = 80
  period              = 300
  statistic           = "Average"

  namespace   = "AWS/EC2"
  metric_name = "CPUUtilization"

  dimensions = {
    InstanceId = module.compute.instance_id
  }

  alarm_actions      = [aws_sns_topic.alerts.arn]
  ok_actions         = [aws_sns_topic.alerts.arn]
  treat_missing_data = "missing"
}

resource "aws_cloudwatch_metric_alarm" "ec2_memory" {
  alarm_name          = "${local.common_name}-memory-high"
  alarm_description   = "EC2 memory utilization exceeds 80 percent."
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  threshold           = 80
  period              = 300
  statistic           = "Average"

  namespace   = "CWAgent"
  metric_name = "mem_used_percent"

  dimensions = {
    InstanceId = module.compute.instance_id
  }

  alarm_actions      = [aws_sns_topic.alerts.arn]
  ok_actions         = [aws_sns_topic.alerts.arn]
  treat_missing_data = "missing"
}

resource "aws_cloudwatch_metric_alarm" "nginx_5xx" {
  alarm_name          = "${local.common_name}-nginx-5xx-high"
  alarm_description   = "More than 10 HTTP 5xx errors within five minutes."
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  threshold           = 10
  period              = 300
  statistic           = "Sum"

  namespace   = local.monitoring_namespace
  metric_name = aws_cloudwatch_log_metric_filter.nginx_5xx.metric_transformation[0].name

  alarm_actions      = [aws_sns_topic.alerts.arn]
  ok_actions         = [aws_sns_topic.alerts.arn]
  treat_missing_data = "notBreaching"
}