resource "aws_ssm_parameter" "app" {
  for_each = var.app_parameters

  name        = "/${var.project_name}/${var.environment}/${each.key}"
  description = "${each.key} configuration for ${var.environment}"
  type        = "String"
  tier        = "Standard"
  value       = each.value

  tags = {
    Name = "${var.common_name}-${each.key}"
  }
}