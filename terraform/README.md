# Terraform Infrastructure

## Configuration

Terraform manages the VPC, subnets, security groups, EC2, RDS, S3, CloudFront, IAM, Secrets Manager and CI/CD resources.

## Environment files

- backend.hcl.example: Remote state configuration template.
- dev.tfvars.example: Development variables.
- prod.tfvars.example: Production variables.

Copy the example files for local use and replace placeholder values.
Never commit actual environment configuration, secrets, private keys, state files or saved plans.

## Development validation

    terraform workspace select dev
    terraform fmt -check -recursive
    terraform validate
    terraform plan -var-file=dev.tfvars -detailed-exitcode

## Plan exit codes

- 0: No changes.
- 1: Error.
- 2: Changes detected.

Always review the plan before applying any infrastructure changes.

## State management

Remote state uses S3 with DynamoDB locking.
Migration to S3 native locking is a future maintenance improvement.

## Environment separation

Development uses the develop branch.
Production uses the main branch.
Keep environment configurations and state separate.

## Latest development validation

Terraform formatting and validation passed.
No infrastructure changes were detected.
