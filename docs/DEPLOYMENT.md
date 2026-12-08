# AWS Deployment Guide

## Architecture

GitHub provides source code for two independent AWS CodePipeline pipelines.

- Backend: GitHub - CodePipeline - CodeBuild - CodeDeploy - EC2.
- Frontend: GitHub - CodePipeline - CodeBuild - S3 - CloudFront.
- API requests: CloudFront - Nginx - Node.js - RDS PostgreSQL.
- Secrets: AWS Secrets Manager.
- Infrastructure: Terraform.

## Prerequisites

- AWS account with appropriate permissions.
- AWS CLI configured with a named profile.
- Terraform.
- Git and GitHub account.
- Node.js 22 and npm.
- SSH public key.
- S3 remote state bucket and configured state locking.

## Development environment

- Terraform workspace: dev.
- GitHub branch: develop.
- Region: ap-south-1.
- Configuration template: terraform/dev.tfvars.example.
- GitHub connection must be approved through the AWS Console.

## Production environment

- Terraform workspace: prod.
- GitHub branch: main.
- Configuration template: terraform/prod.tfvars.example.
- Production deployment requires separate configuration and review.
- Production infrastructure has not yet been validated.

## Operations

- Use AWS Systems Manager to access the backend securely.
- Check PM2 under the ubuntu user.
- Confirm Nginx and CodeDeploy agent service health.
- Verify the application and API through CloudFront.
- Review running infrastructure costs before leaving resources active.

## Known limitations

- The development backend uses a single EC2 instance.
- In-place deployments can cause brief service interruption.
- DynamoDB state locking produces a Terraform deprecation warning.
- Monitoring, security alerts and production deployment are addressed in subsequent phases.

## Additional documentation

See phase3-cicd.md, phase3-validation.md and the Terraform README.
