locals {
  dashboard_metrics = [
    {
      title   = "EC2 CPU Utilization"
      metrics = [["AWS/EC2", "CPUUtilization", "InstanceId", module.compute.instance_id]]
      stat    = "Average"
    },
    {
      title   = "EC2 Memory Utilization"
      metrics = [["CWAgent", "mem_used_percent", "InstanceId", module.compute.instance_id]]
      stat    = "Average"
    },
    {
      title   = "EC2 Disk Utilization"
      metrics = [["CWAgent", "disk_used_percent", "InstanceId", module.compute.instance_id]]
      stat    = "Average"
    },
    {
      title   = "Nginx HTTP 5xx Errors"
      metrics = [[local.monitoring_namespace, "ServerErrorCount"]]
      stat    = "Sum"
    },
    {
      title   = "RDS CPU Utilization"
      metrics = [["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", aws_db_instance.main.identifier]]
      stat    = "Average"
    },
    {
      title   = "RDS Database Connections"
      metrics = [["AWS/RDS", "DatabaseConnections", "DBInstanceIdentifier", aws_db_instance.main.identifier]]
      stat    = "Average"
    },
    {
      title   = "RDS Free Storage Space"
      metrics = [["AWS/RDS", "FreeStorageSpace", "DBInstanceIdentifier", aws_db_instance.main.identifier]]
      stat    = "Average"
    }
  ]
}

resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "${local.common_name}-dashboard"

  dashboard_body = jsonencode({
    widgets = [
      for index, metric in local.dashboard_metrics : {
        type   = "metric"
        x      = (index % 2) * 12
        y      = floor(index / 2) * 6
        width  = 12
        height = 6

        properties = {
          title   = metric.title
          metrics = metric.metrics
          period  = 300
          stat    = metric.stat
          region  = var.aws_region
          view    = "timeSeries"
        }
      }
    ]
  })
}