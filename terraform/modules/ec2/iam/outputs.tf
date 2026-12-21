output "role_name" {
  description = "Application EC2 IAM role name"
  value       = aws_iam_role.ec2.name
}

output "instance_profile_name" {
  description = "Application EC2 instance profile name"
  value       = aws_iam_instance_profile.ec2.name

  depends_on = [
    aws_iam_role_policy_attachment.ec2_ssm,
    aws_iam_role_policy_attachment.ec2_cloudwatch,
    aws_iam_role_policy.ec2_secrets,
    aws_iam_role_policy.ec2_ecr_pull,
    aws_iam_role_policy.ec2_parameters
  ]
}