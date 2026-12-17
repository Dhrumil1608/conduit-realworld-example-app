# AWS Deployment Guide

## Current Architecture

- Source control: GitHub
- CI/CD: GitHub Actions
- AWS authentication: GitHub OpenID Connect (OIDC)
- Backend packaging: Docker
- Container registry: Amazon ECR
- Backend deployment: AWS Systems Manager Run Command
- Backend runtime: Docker on Amazon EC2
- Reverse proxy: Nginx
- Database: Amazon RDS PostgreSQL
- Frontend hosting: Amazon S3 and CloudFront
- Application configuration: AWS Systems Manager Parameter Store
- Credentials: AWS Secrets Manager
- Monitoring and logging: Amazon CloudWatch
- Infrastructure management: Terraform

## Development Environment

- GitHub branch: develop
- GitHub environment: dev
- Terraform workspace: dev
- AWS region: ap-south-1
- Backend automatic deployment: Enabled
- Frontend automatic deployment: Enabled

## Backend Deployment Flow

1. GitHub Actions executes the backend workflow.
2. The workflow authenticates to AWS using OIDC.
3. The backend Docker image is built and tagged using the Git commit SHA.
4. The image is published to Amazon ECR and scanned.
5. AWS Systems Manager invokes the deployment process on EC2.
6. Application configuration and credentials are retrieved securely.
7. Database migrations are executed.
8. The backend container is started and validated.
9. The previous container is restored if the application deployment fails during the supported rollback stages.

Container rollback does not automatically reverse database migrations.

## Frontend Deployment Flow

1. GitHub Actions builds the frontend application.
2. The generated frontend files are uploaded to Amazon S3.
3. CloudFront cache invalidation is initiated.
4. Application availability is verified.

## Production Environment

- GitHub branch: main
- GitHub environment: prod
- Terraform workspace: prod

Production infrastructure is not currently provisioned.

Production deployment remains disabled using repository and environment deployment gates. Provisioning and enabling production require separate validation and approval.

## Security

- GitHub Actions uses temporary AWS credentials through OIDC.
- EC2 uses an IAM instance role.
- Application credentials are stored in Secrets Manager.
- Non-sensitive application configuration is stored in Parameter Store.
- Backend containers run as a non-root user.
- The backend container is exposed locally through Nginx.
- PostgreSQL is hosted in private subnets.
- Sensitive configuration, credentials, Terraform state and saved plans must not be committed to Git.

## Operational Validation

Use AWS Systems Manager Session Manager to access the EC2 instance.

Verify Docker, Nginx, container health, CloudWatch logging and application availability.

Review GitHub Actions deployment history and ECR image scan findings regularly.

## Known Limitations

- A single EC2 instance hosts the development backend.
- Container replacement may cause a brief service interruption.
- Container rollback does not provide database rollback.
- Container and npm dependency vulnerabilities require ongoing review.
- Production infrastructure is not currently provisioned.
- DynamoDB-based Terraform state locking is scheduled for maintenance.

## Infrastructure Management

Terraform uses reusable modules introduced in Phase 10.

Review Terraform plans before applying infrastructure changes. Preserve existing state migration declarations.

## Additional Documentation

- [Terraform Infrastructure](../terraform/README.md)
- [Phase 7 - Parameter Store](phase7-parameter-store.md)
- [Phase 8 - Docker and ECR](phase8-docker-ecr.md)
- [Phase 9 - GitHub Actions](phase9-github-actions.md)
- [Phase 10 - Terraform Modularization](phase10-terraform-modularization.md)
