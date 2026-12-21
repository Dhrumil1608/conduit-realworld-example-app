# Terraform Infrastructure

## Overview

Terraform manages the AWS infrastructure required to deploy and operate the Conduit RealWorld application.

Phase 10 reorganized the infrastructure into twelve reusable Terraform modules while preserving existing development resources. Phases 11 and 12 introduced two additional modules, bringing the current total to fourteen.

## Module Inventory

| Module | Responsibility |
|---|---|
| networking | VPC, subnets, internet gateway and route tables |
| security_groups | EC2 and RDS network access controls |
| compute | EC2, Elastic IP and server bootstrap |
| database | PostgreSQL RDS instance and database configuration |
| frontend | S3 frontend hosting and CloudFront |
| iam | EC2 IAM roles, permissions and instance profile |
| ecr | Backend container repository and lifecycle policy |
| configuration | Parameter Store and Secrets Manager |
| github_actions | GitHub OIDC, deployment IAM and SSM deployment document |
| monitoring | CloudWatch logs, metrics, alarms and notifications |
| security | Security monitoring and event rules |
| cost_management | AWS budget monitoring |
| weekend_scheduler | Automated development EC2 and RDS weekend stop/start schedules |
| vpc_endpoints | S3 gateway and optional Secrets Manager interface endpoints |

## Root Module

The root module coordinates child modules, shared variables, provider configuration, environment naming, outputs and workspace safeguards.

## Environment Separation

| Environment | Workspace | Branch | Status |
|---|---|---|---|
| Development | dev | develop | Active |
| Production | prod | main | Not currently provisioned |

## Configuration Files

- backend.hcl.example: Remote state configuration template.
- dev.tfvars.example: Development configuration template.
- prod.tfvars.example: Production configuration template.
- versions.tf: Terraform and provider version constraints.
- moved.tf: Historical resource address migrations.

Actual environment configuration, credentials, state files, private keys and saved plans must remain outside version control.

## Terraform Validation

Execute the following commands from the repository root using the existing initialized backend and correct AWS credentials.

    terraform -chdir=terraform workspace show
    terraform -chdir=terraform fmt -check -recursive
    terraform -chdir=terraform validate
    terraform -chdir=terraform plan -var-file=dev.tfvars -detailed-exitcode

## Plan Exit Codes

- 0: No changes detected.
- 1: An error occurred.
- 2: Changes detected, including applicable state address migrations.

Review the complete plan before applying any changes.

## State Management

Remote Terraform state is stored in Amazon S3 using the conduit-tf-locks DynamoDB table for state locking, as required by the capstone. The DynamoDB locking deprecation warning is expected.

Separate Terraform workspaces isolate development and production state.

Historical moved blocks must be preserved to support safe migration of existing Terraform environments.

Terraform state files, backend configuration containing environment-specific values and saved Terraform plans must not be committed to Git.

## Phase 10 Validation Baseline

- Terraform modules: 12
- Total state entries: 116
- Managed resource entries: 102
- Data source entries: 14
- Entries within child modules: 113
- Root-level entries: 3

All twelve module migrations completed without creating, modifying or destroying existing managed resources during the migration.

Final Terraform validation confirmed zero infrastructure drift.

## Documentation

- [AWS Deployment Guide](../docs/DEPLOYMENT.md)
- [Phase 9 - GitHub Actions](../docs/phase9-github-actions.md)
- [Phase 10 - Terraform Modularization](../docs/phase10-terraform-modularization.md)
- [Phase 11 - AWS Cost Report](../docs/COST-REPORT.md)
- [Phase 12 - VPC Endpoints](../docs/phase12-vpc-endpoints.md)

## Legacy AWS CI/CD

The original CodePipeline, CodeBuild and CodeDeploy configuration
is retained for capstone requirement alignment.

Both environments use `enable_codepipeline = false`.

The original BuildSpec, AppSpec, PM2 configuration and deployment
scripts are retained for historical comparison. GitHub Actions,
OIDC, Docker, ECR and SSM remain the active deployment architecture.

The legacy pipeline requires a compatible PM2/CodeDeploy host and
GitHub connection approval before it can be used. It must not be
enabled alongside the active Docker-based deployment.

Validation confirmed zero infrastructure drift, 124 existing
development state entries, and no active CodePipeline, CodeBuild
or CodeDeploy resources.