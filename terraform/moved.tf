# Phase 10 - Networking module migration.

moved {
  from = aws_vpc.main
  to   = module.networking.aws_vpc.main
}

moved {
  from = aws_internet_gateway.main
  to   = module.networking.aws_internet_gateway.main
}

moved {
  from = aws_subnet.public
  to   = module.networking.aws_subnet.public
}

moved {
  from = aws_subnet.private
  to   = module.networking.aws_subnet.private
}

moved {
  from = aws_route_table.public
  to   = module.networking.aws_route_table.public
}

moved {
  from = aws_route_table.private
  to   = module.networking.aws_route_table.private
}

moved {
  from = aws_route_table_association.public
  to   = module.networking.aws_route_table_association.public
}

moved {
  from = aws_route_table_association.private
  to   = module.networking.aws_route_table_association.private
}

# Phase 10 - Security groups module migration.

moved {
  from = aws_security_group.ec2
  to   = module.security_groups.aws_security_group.ec2
}

moved {
  from = aws_security_group.rds
  to   = module.security_groups.aws_security_group.rds
}

moved {
  from = data.aws_ec2_managed_prefix_list.cloudfront_origin_facing
  to   = module.security_groups.data.aws_ec2_managed_prefix_list.cloudfront_origin_facing
}

# Compute module state migration.

moved {
  from = aws_key_pair.app
  to   = module.compute.aws_key_pair.app
}

moved {
  from = data.aws_ami.ubuntu
  to   = module.compute.data.aws_ami.ubuntu
}

moved {
  from = aws_instance.app
  to   = module.compute.aws_instance.app
}

moved {
  from = aws_eip.app
  to   = module.compute.aws_eip.app
}

# Database module state migration.

moved {
  from = aws_db_instance.main
  to   = module.database.aws_db_instance.main
}

moved {
  from = aws_db_subnet_group.main
  to   = module.database.aws_db_subnet_group.main
}

moved {
  from = aws_db_parameter_group.postgres
  to   = module.database.aws_db_parameter_group.postgres
}

moved {
  from = random_password.db
  to   = module.database.random_password.db
}

# Frontend module state migration.

moved {
  from = aws_s3_bucket.frontend
  to   = module.frontend.aws_s3_bucket.frontend
}

moved {
  from = aws_s3_bucket_public_access_block.frontend
  to   = module.frontend.aws_s3_bucket_public_access_block.frontend
}

moved {
  from = aws_s3_bucket_ownership_controls.frontend
  to   = module.frontend.aws_s3_bucket_ownership_controls.frontend
}

moved {
  from = aws_s3_bucket_server_side_encryption_configuration.frontend
  to   = module.frontend.aws_s3_bucket_server_side_encryption_configuration.frontend
}

moved {
  from = aws_s3_bucket_policy.frontend
  to   = module.frontend.aws_s3_bucket_policy.frontend
}

moved {
  from = aws_cloudfront_origin_access_control.frontend
  to   = module.frontend.aws_cloudfront_origin_access_control.frontend
}

moved {
  from = aws_cloudfront_distribution.main
  to   = module.frontend.aws_cloudfront_distribution.main
}

moved {
  from = data.aws_cloudfront_cache_policy.caching_optimized
  to   = module.frontend.data.aws_cloudfront_cache_policy.caching_optimized
}

moved {
  from = data.aws_cloudfront_cache_policy.caching_disabled
  to   = module.frontend.data.aws_cloudfront_cache_policy.caching_disabled
}

moved {
  from = data.aws_cloudfront_origin_request_policy.all_viewer_except_host_header
  to   = module.frontend.data.aws_cloudfront_origin_request_policy.all_viewer_except_host_header
}

# EC2 IAM module migration

moved {
  from = aws_iam_role.ec2
  to   = module.iam.aws_iam_role.ec2
}

moved {
  from = aws_iam_instance_profile.ec2
  to   = module.iam.aws_iam_instance_profile.ec2
}

moved {
  from = aws_iam_role_policy_attachment.ec2_ssm
  to   = module.iam.aws_iam_role_policy_attachment.ec2_ssm
}

moved {
  from = aws_iam_role_policy_attachment.ec2_cloudwatch
  to   = module.iam.aws_iam_role_policy_attachment.ec2_cloudwatch
}

moved {
  from = aws_iam_role_policy.ec2_secrets
  to   = module.iam.aws_iam_role_policy.ec2_secrets
}

moved {
  from = aws_iam_role_policy.ec2_parameters
  to   = module.iam.aws_iam_role_policy.ec2_parameters
}

moved {
  from = aws_iam_role_policy.ec2_ecr_pull
  to   = module.iam.aws_iam_role_policy.ec2_ecr_pull
}

moved {
  from = data.aws_iam_policy_document.ec2_assume_role
  to   = module.iam.data.aws_iam_policy_document.ec2_assume_role
}

moved {
  from = data.aws_iam_policy_document.ec2_secrets
  to   = module.iam.data.aws_iam_policy_document.ec2_secrets
}

moved {
  from = data.aws_iam_policy_document.ec2_parameters
  to   = module.iam.data.aws_iam_policy_document.ec2_parameters
}

moved {
  from = data.aws_iam_policy_document.ec2_ecr_pull
  to   = module.iam.data.aws_iam_policy_document.ec2_ecr_pull
}

# ECR module migration

moved {
  from = aws_ecr_repository.backend
  to   = module.ecr.aws_ecr_repository.backend
}

moved {
  from = aws_ecr_lifecycle_policy.backend
  to   = module.ecr.aws_ecr_lifecycle_policy.backend
}

# Configuration and secrets module migration

moved {
  from = random_password.jwt
  to   = module.configuration.random_password.jwt
}

moved {
  from = aws_secretsmanager_secret.db
  to   = module.configuration.aws_secretsmanager_secret.db
}

moved {
  from = aws_secretsmanager_secret_version.db
  to   = module.configuration.aws_secretsmanager_secret_version.db
}

moved {
  from = aws_secretsmanager_secret.app
  to   = module.configuration.aws_secretsmanager_secret.app
}

moved {
  from = aws_secretsmanager_secret_version.app
  to   = module.configuration.aws_secretsmanager_secret_version.app
}

moved {
  from = aws_ssm_parameter.app
  to   = module.configuration.aws_ssm_parameter.app
}

# GitHub Actions module migration

moved {
  from = aws_iam_openid_connect_provider.github
  to   = module.github_actions.aws_iam_openid_connect_provider.github
}

moved {
  from = aws_iam_role.github_actions
  to   = module.github_actions.aws_iam_role.github_actions
}

moved {
  from = aws_iam_role_policy.github_actions
  to   = module.github_actions.aws_iam_role_policy.github_actions
}

moved {
  from = aws_iam_role_policy.github_actions_ssm
  to   = module.github_actions.aws_iam_role_policy.github_actions_ssm
}

moved {
  from = aws_ssm_document.deploy_container
  to   = module.github_actions.aws_ssm_document.deploy_container
}

moved {
  from = data.aws_iam_policy_document.github_actions_assume_role
  to   = module.github_actions.data.aws_iam_policy_document.github_actions_assume_role
}

moved {
  from = data.aws_iam_policy_document.github_actions_permissions
  to   = module.github_actions.data.aws_iam_policy_document.github_actions_permissions
}

moved {
  from = data.aws_iam_policy_document.github_actions_ssm
  to   = module.github_actions.data.aws_iam_policy_document.github_actions_ssm
}

# Monitoring module migration.

moved {
  from = aws_cloudwatch_log_group.monitoring
  to   = module.monitoring.aws_cloudwatch_log_group.monitoring
}

moved {
  from = aws_cloudwatch_log_metric_filter.nginx_5xx
  to   = module.monitoring.aws_cloudwatch_log_metric_filter.nginx_5xx
}

moved {
  from = aws_cloudwatch_metric_alarm.ec2_cpu
  to   = module.monitoring.aws_cloudwatch_metric_alarm.ec2_cpu
}

moved {
  from = aws_cloudwatch_metric_alarm.ec2_memory
  to   = module.monitoring.aws_cloudwatch_metric_alarm.ec2_memory
}

moved {
  from = aws_cloudwatch_metric_alarm.nginx_5xx
  to   = module.monitoring.aws_cloudwatch_metric_alarm.nginx_5xx
}

moved {
  from = aws_cloudwatch_dashboard.main
  to   = module.monitoring.aws_cloudwatch_dashboard.main
}

moved {
  from = aws_cloudwatch_log_group.alarm_events
  to   = module.monitoring.aws_cloudwatch_log_group.alarm_events
}

moved {
  from = aws_cloudwatch_event_rule.alarm_state
  to   = module.monitoring.aws_cloudwatch_event_rule.alarm_state
}

moved {
  from = aws_cloudwatch_log_resource_policy.alarm_events
  to   = module.monitoring.aws_cloudwatch_log_resource_policy.alarm_events
}

moved {
  from = aws_cloudwatch_event_target.alarm_logs
  to   = module.monitoring.aws_cloudwatch_event_target.alarm_logs
}

moved {
  from = aws_sns_topic.alerts
  to   = module.monitoring.aws_sns_topic.alerts
}

moved {
  from = aws_sns_topic_subscription.email
  to   = module.monitoring.aws_sns_topic_subscription.email
}

# Security and auditing module migration.

moved {
  from = aws_s3_bucket.cloudtrail
  to   = module.security.aws_s3_bucket.cloudtrail
}

moved {
  from = aws_s3_bucket_public_access_block.cloudtrail
  to   = module.security.aws_s3_bucket_public_access_block.cloudtrail
}

moved {
  from = aws_s3_bucket_server_side_encryption_configuration.cloudtrail
  to   = module.security.aws_s3_bucket_server_side_encryption_configuration.cloudtrail
}

moved {
  from = aws_s3_bucket_lifecycle_configuration.cloudtrail
  to   = module.security.aws_s3_bucket_lifecycle_configuration.cloudtrail
}

moved {
  from = aws_s3_bucket_policy.cloudtrail
  to   = module.security.aws_s3_bucket_policy.cloudtrail
}

moved {
  from = aws_cloudwatch_log_group.cloudtrail
  to   = module.security.aws_cloudwatch_log_group.cloudtrail
}

moved {
  from = aws_iam_role.cloudtrail
  to   = module.security.aws_iam_role.cloudtrail
}

moved {
  from = aws_iam_role_policy.cloudtrail_logs
  to   = module.security.aws_iam_role_policy.cloudtrail_logs
}

moved {
  from = aws_cloudtrail.account
  to   = module.security.aws_cloudtrail.account
}

moved {
  from = aws_iam_role.global_event_forwarder
  to   = module.security.aws_iam_role.global_event_forwarder
}

moved {
  from = aws_iam_role_policy.global_event_forwarder
  to   = module.security.aws_iam_role_policy.global_event_forwarder
}

moved {
  from = aws_cloudwatch_event_rule.global_security
  to   = module.security.aws_cloudwatch_event_rule.global_security
}

moved {
  from = aws_cloudwatch_event_target.global_security
  to   = module.security.aws_cloudwatch_event_target.global_security
}

moved {
  from = aws_cloudwatch_event_rule.regional_security
  to   = module.security.aws_cloudwatch_event_rule.regional_security
}

moved {
  from = aws_cloudwatch_event_target.security_sns
  to   = module.security.aws_cloudwatch_event_target.security_sns
}

moved {
  from = aws_cloudwatch_log_metric_filter.access_denied
  to   = module.security.aws_cloudwatch_log_metric_filter.access_denied
}

moved {
  from = aws_cloudwatch_metric_alarm.access_denied
  to   = module.security.aws_cloudwatch_metric_alarm.access_denied
}

moved {
  from = aws_sns_topic_policy.alerts
  to   = module.monitoring.aws_sns_topic_policy.alerts
}

# Cost management module migration.

moved {
  from = aws_budgets_budget.monthly
  to   = module.cost_management.aws_budgets_budget.monthly
}