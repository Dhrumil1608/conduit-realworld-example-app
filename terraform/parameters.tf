resource "aws_ssm_parameter" "app" {
  for_each = var.app_parameters

  name        = "/${var.project_name}/${local.environment}/${each.key}"
  description = "${each.key} configuration for ${local.environment}"
  type        = "String"
  tier        = "Standard"
  value       = each.value

  tags = {
    Name = "${local.common_name}-${each.key}"
  }
}