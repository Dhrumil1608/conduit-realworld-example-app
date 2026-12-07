locals {
  monitoring_log_groups = {
    nginx_access = "/aws/ec2/${local.common_name}/nginx/access"
    nginx_error  = "/aws/ec2/${local.common_name}/nginx/error"
    app_output   = "/aws/ec2/${local.common_name}/application/output"
    app_error    = "/aws/ec2/${local.common_name}/application/error"
    bootstrap    = "/aws/ec2/${local.common_name}/bootstrap"
  }

  monitoring_namespace = "${var.project_name}/${local.environment}"
}

resource "aws_cloudwatch_log_group" "monitoring" {
  for_each = local.monitoring_log_groups

  name              = each.value
  retention_in_days = var.monitoring_log_retention_days
}

resource "aws_cloudwatch_log_metric_filter" "nginx_5xx" {
  name           = "${local.common_name}-nginx-5xx"
  log_group_name = aws_cloudwatch_log_group.monitoring["nginx_access"].name

  pattern = "[ip, ident, user, timestamp, request, status_code=5*, bytes, referer, agent]"

  metric_transformation {
    name          = "ServerErrorCount"
    namespace     = local.monitoring_namespace
    value         = "1"
    default_value = 0
    unit          = "Count"
  }
}