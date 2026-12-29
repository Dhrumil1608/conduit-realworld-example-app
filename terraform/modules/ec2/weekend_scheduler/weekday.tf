variable "environment" {
  description = "Environment to which the schedules apply"
  type        = string
  default     = "dev"
}

locals {
  weekday_stop_expression  = "cron(0 19 ? * MON-THU *)"
  weekday_start_expression = "cron(0 10 ? * TUE-FRI *)"

  weekday_schedules = {
    ec2-weekday-stop = merge(local.schedules["ec2-stop"], {
      description = "Stop ${var.environment} EC2 Monday to Thursday at 19:00 IST"
      expression  = local.weekday_stop_expression
    })

    ec2-weekday-start = merge(local.schedules["ec2-start"], {
      description = "Start ${var.environment} EC2 Tuesday to Friday at 10:00 IST"
      expression  = local.weekday_start_expression
    })

    rds-weekday-stop = merge(local.schedules["rds-stop"], {
      description = "Stop ${var.environment} RDS Monday to Thursday at 19:00 IST"
      expression  = local.weekday_stop_expression
    })

    rds-weekday-start = merge(local.schedules["rds-start"], {
      description = "Start ${var.environment} RDS Tuesday to Friday at 10:00 IST"
      expression  = local.weekday_start_expression
    })
  }
}
