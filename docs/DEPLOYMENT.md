# AWS Deployment Guide

## Scope

This guide covers the Conduit RealWorld capstone's Terraform and GitHub Actions architecture. Development is deployed in ap-south-1. Production was temporarily deployed in Phase 5, before the CI/CD migration, and subsequently removed to control costs. The final architecture has not been independently rebuilt in a fresh account; the steps below are a documented procedure, not a claim of completed fresh-account validation.

See [Architecture](ARCHITECTURE.md), [Terraform](../terraform/README.md), [GitHub Actions](phase9-github-actions.md), and [Cost Report](COST-REPORT.md).

## 1. Prerequisites

Install Git, AWS CLI v2, Terraform >= 1.10, GitHub CLI, Node.js 22/npm, OpenSSH and the Session Manager plugin. Docker is useful for local container builds. Use an authorized IAM identity or temporary credentials, not root credentials. Review expected AWS charges before provisioning.

Fork the repository for an independent deployment. Clone your own fork; ensure main and develop contain the final workflows.

```cmd
git clone https://github.com/YOUR_USERNAME/conduit-realworld-example-app.git
cd conduit-realworld-example-app
aws configure --profile aws-learning
set AWS_PROFILE=aws-learning
set AWS_REGION=ap-south-1
set AWS_PAGER=
aws sts get-caller-identity
terraform version
gh auth status
```

## 2. Bootstrap remote state (new account only)

Do not recreate or change an existing deployment's state bucket, key or workspace prefix. Choose a globally unique bucket name in your account, replacing the account placeholder.

```cmd
set ACCOUNT_ID=YOUR_AWS_ACCOUNT_ID
set STATE_BUCKET=conduit-tfstate-%ACCOUNT_ID%
aws s3api create-bucket --bucket %STATE_BUCKET% --region ap-south-1 --create-bucket-configuration LocationConstraint=ap-south-1
aws s3api put-bucket-versioning --bucket %STATE_BUCKET% --versioning-configuration Status=Enabled
aws s3api put-public-access-block --bucket %STATE_BUCKET% --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
aws s3api get-bucket-encryption --bucket %STATE_BUCKET%
copy terraform\backend.hcl.example terraform\backend.hcl
notepad terraform\backend.hcl
```

Set the actual bucket name in the configuration:

```hcl
bucket               = "conduit-tfstate-YOUR_ACCOUNT_ID"
key                  = "conduit/dev/terraform.tfstate"
region               = "ap-south-1"
workspace_key_prefix = "env:"
encrypt              = true
dynamodb_table       = "conduit-tf-locks"
```

Restrict state and lock access to authorized Terraform operators. DynamoDB state locking is used as required by the capstone. The existing conduit-tf-locks table has a String partition key named LockID. Create this table before initialization when deploying into a fresh account. The Terraform deprecation warning is expected. Non-default workspace state is stored under the workspace prefix and name; do not alter these for existing state. State and saved plans can contain credentials and must never be published.

If the AWS account already has a GitHub OIDC provider or other shared resources, reconcile their ownership before applying; do not create duplicate providers.

## 3. Configure development

```cmd
copy terraform\dev.tfvars.example terraform\dev.tfvars
notepad terraform\dev.tfvars
ssh-keygen -t rsa -b 4096 -f "%USERPROFILE%\.ssh\conduit-dev"
set REPO=YOUR_USERNAME/conduit-realworld-example-app
gh api repos/%REPO% --jq "{repository: .full_name, repository_id: .id, owner_id: .owner.id}"
```

Skip key generation if using an existing dedicated key. Never overwrite an existing private key. Update the SSH public key path, restrict the IPv4 SSH CIDR to the administrator's trusted address, and review region, AZs, project name, instance and database sizing, alert email, budget, and application parameters. Prefer Session Manager for access.

For development:

```hcl
environment              = "dev"
create_account_resources = true
ami_id                   = null
github_oidc_subject_prefix = "repo:OWNER@OWNER_ID/REPOSITORY@REPOSITORY_ID"
```

Replace the OIDC placeholders with the exact subject prefix used by the repository. The older GitHub subject format without IDs may be used by some repositories; verify the actual configuration. Terraform appends the environment and uses exact StringEquals. Never use wildcard repository trust. Legacy github_repository and github_branch inputs do not control the current trust relationship.

Set app_parameters ENVIRONMENT to dev. For an existing deployment retain its pinned AMI to avoid replacement. Customize the Owner tag in locals.tf and providers.tf if needed. Keep actual tfvars and keys outside Git.

## 4. Provision infrastructure

```cmd
terraform -chdir=terraform init -backend-config=backend.hcl
terraform -chdir=terraform workspace list
```

For a new backend, create dev; otherwise select the existing workspace:

```cmd
terraform -chdir=terraform workspace new dev
```

Or:

```cmd
terraform -chdir=terraform workspace select dev
```

```cmd
terraform -chdir=terraform workspace show
terraform -chdir=terraform fmt -check -recursive
terraform -chdir=terraform validate
terraform -chdir=terraform plan -var-file=dev.tfvars -out=dev-deployment.tfplan
```

Inspect the plan in full. Only after reviewing the account, workspace, costs and changes, apply the saved plan.

```cmd
terraform -chdir=terraform apply dev-deployment.tfplan
```

Wait for EC2 bootstrap, RDS availability and CloudFront deployment. Confirm the SNS subscription email. Do not proceed if resources are stopped by the weekend schedule.

## 5. Configure GitHub Actions

Create environments dev and prod in Settings > Environments. Restrict dev to develop and prod to main, with appropriate protection/approval rules where supported. For a new deployment, initially set repository variable ENABLE_PROD_RELEASE to false until the production infrastructure and configuration have been validated.

Read Terraform outputs from the correct workspace:

```cmd
terraform -chdir=terraform workspace show
terraform -chdir=terraform output -raw github_actions_role_arn
terraform -chdir=terraform output -raw backend_ecr_repository_url
terraform -chdir=terraform output -raw frontend_bucket
terraform -chdir=terraform output -raw cloudfront_id
terraform -chdir=terraform output -raw cloudfront_url
terraform -chdir=terraform output -raw ssm_deploy_document
terraform -chdir=terraform output -raw instance_id
terraform -chdir=terraform output -raw db_identifier
```

Configure environment variables in dev:

| Variable | Value |
|---|---|
| AWS_ACCOUNT_ID | Verified 12-digit AWS account ID |
| AWS_REGION | Deployment region |
| APPLICATION_URL | cloudfront_url output |
| CLOUDFRONT_ID | cloudfront_id output |
| FRONTEND_BUCKET | frontend_bucket output |
| ECR_REPOSITORY_URL | backend_ecr_repository_url output |
| EC2_NAME_TAG | EC2 Name tag (default conduit-realworld-dev-app) |
| SSM_DEPLOY_DOCUMENT | ssm_deploy_document output |
| BACKEND_DEPLOY_ENABLED | true when approved |
| FRONTEND_DEPLOY_ENABLED | true when approved |

Add environment secret AWS_ROLE_ARN using github_actions_role_arn. No long-lived AWS access keys are required by GitHub Actions. For a new deployment, keep both production deployment variables false until production infrastructure is explicitly approved and validated.

## 6. Deploy the application

Confirm EC2 is running, status checks pass, RDS is available and SSM lists the instance as online. Connect using the actual instance ID:

```cmd
aws ssm start-session --target YOUR_INSTANCE_ID
```

Inside the Linux session:

```bash
sudo cloud-init status --wait
sudo systemctl is-active docker containerd nginx
sudo docker ps
exit
```

The first deployment may have no existing container to roll back to. A fresh-account first deployment has not yet been demonstrated with the final architecture.

Dispatch backend first, then frontend after backend success. Workflows must exist on the default branch for manual dispatch.

```cmd
gh workflow run backend.yml --repo %REPO% --ref develop
gh run list --repo %REPO% --branch develop --limit 5
```

The backend workflow tests and builds the AMD64 Docker image, authenticates through OIDC, publishes an immutable Git SHA image to ECR, executes the SSM deployment document, runs database migrations, starts the container and verifies the API. A failed deployment should be investigated through workflow and SSM command output without printing secret values.

```cmd
gh workflow run frontend.yml --repo %REPO% --ref develop
gh run list --repo %REPO% --branch develop --limit 5
```

The frontend workflow tests and builds the React/Vite application, synchronizes S3 assets, invalidates CloudFront and verifies availability. Do not run deployments during scheduled shutdown.

## 7. Validate application and operations

```cmd
set APPLICATION_URL=https://YOUR_DISTRIBUTION.cloudfront.net
curl.exe -fsS -o NUL -w "HTTP: %{http_code}\n" %APPLICATION_URL%/
curl.exe -fsS %APPLICATION_URL%/api/tags
```

Expected: frontend HTTP 200 and API JSON with a tags array. Use a dedicated test account to verify signup, login, article create/read/update, comments and favorites. Verify persistence after restart when approved; remove test content afterward.

Run the local test suite with npm ci --include=dev followed by npm run test -- --run. Check Docker health, Nginx, CloudWatch logs/alarms, CloudTrail security events, AccessDenied alarms, ECR scan findings, and AWS Budget notifications. Confirm SNS subscriptions. Budget alerts are not a spending cap.

## 8. Weekend scheduling and manual recovery

| Action | Time (Asia/Kolkata) |
|---|---|
| EC2 and RDS stop | Friday 18:30 |
| EC2 and RDS start | Monday 10:00 |

Development only. The S3 frontend remains available, but API traffic fails while compute/database are stopped or recovering. Storage, backups, IPv4 and other continuing charges may remain.

For approved manual maintenance, use the exact resource IDs. Stop EC2 first, then RDS:

```cmd
aws ec2 stop-instances --instance-ids YOUR_INSTANCE_ID
aws ec2 wait instance-stopped --instance-ids YOUR_INSTANCE_ID
aws rds stop-db-instance --db-instance-identifier YOUR_DB_IDENTIFIER
```

Start RDS first, wait, then EC2:

```cmd
aws rds start-db-instance --db-instance-identifier YOUR_DB_IDENTIFIER
aws rds wait db-instance-available --db-instance-identifier YOUR_DB_IDENTIFIER
aws ec2 start-instances --instance-ids YOUR_INSTANCE_ID
aws ec2 wait instance-status-ok --instance-ids YOUR_INSTANCE_ID
```

Check Docker service and container health through SSM, then check the API. Manual operations do not disable the schedules.

## 9. VPC endpoints

Development retains the S3 gateway endpoint on its public and private route tables. The Secrets Manager interface endpoint was tested with private DNS, private connectivity and CloudTrail evidence, then removed to avoid hourly charges. The default enable_secretsmanager_interface_endpoint value is false. Enable it only for an approved test and review the resulting plan and costs.

## 10. Rollback

During supported failure stages, the deployment script can restore a previous container. For manual recovery, identify a known-good immutable image tag in ECR, verify database compatibility, invoke the approved SSM deployment document in deploy mode with that tag, and verify container and API health. Container rollback does not undo database migrations. Back up the database before potentially destructive changes.

## 11. Production

Production uses main, GitHub environment prod and Terraform workspace prod. The production environment was successfully provisioned and validated on 22 December 2026. Before creating it, approve costs and verify development-owned shared account resources exist.

```cmd
copy terraform\prod.tfvars.example terraform\prod.tfvars
notepad terraform\prod.tfvars
```

Configure environment = "prod", create_account_resources = false, app_parameters ENVIRONMENT = prod, the exact OIDC subject, separate network and SSH key, backup and deletion-protection settings. Create or select prod, then verify and plan:

```cmd
terraform -chdir=terraform workspace select prod
terraform -chdir=terraform workspace show
terraform -chdir=terraform plan -var-file=prod.tfvars -out=prod-deployment.tfplan
```

If prod does not yet exist, use workspace new prod instead of select. Review and approve any apply separately. Populate prod environment variables and secret from production outputs, not dev. Only then enable ENABLE_PROD_RELEASE and both environment deployment gates, run backend and frontend workflows against main, and validate production. Keep production gates disabled when not required.

## 12. HTTPS and limitations

CloudFront provides viewer HTTPS on its generated domain and redirects HTTP. Frontend and API share that endpoint. The CloudFront-to-EC2 origin uses HTTP. Phase 6 custom domain, DNS, custom certificate and origin-side TLS are intentionally deferred. Development uses one EC2 instance and Single-AZ RDS. Weekend shutdown intentionally interrupts API availability.

## 13. Maintenance and cleanup

Use the correct workspace and matching tfvars. Review every plan, preserve moved blocks and existing AMI pins, and retain native state locking. Detailed plan exit codes are 0 (no changes), 1 (error), 2 (changes).

Before permanent teardown, disable deployment gates, verify the account and workspace, back up data, review deletion protection and final snapshots, and address retained S3/ECR content deliberately. Destroy production before development-owned shared resources if removing both environments.

Example for approved development teardown only:

```cmd
terraform -chdir=terraform workspace select dev
terraform -chdir=terraform workspace show
terraform -chdir=terraform plan -destroy -var-file=dev.tfvars -out=dev-destroy.tfplan
```

Inspect the plan. Apply only after explicit approval of permanent deletion:

```cmd
terraform -chdir=terraform apply dev-destroy.tfplan
```

Verify state and remaining AWS resources, then review billing. Keep the state bucket and versions until recovery and retention requirements are satisfied. Do not delete the state bucket as part of routine application teardown.

## References

- [Terraform S3 backend](https://developer.hashicorp.com/terraform/language/backend/s3)
- [GitHub OIDC reference](https://docs.github.com/en/actions/reference/security/oidc)
- [GitHub environment protection](https://docs.github.com/en/actions/reference/workflows-and-actions/deployments-and-environments)
- [AWS credentials action](https://github.com/aws-actions/configure-aws-credentials)
