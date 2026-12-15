# Phase 9 - GitHub Actions CI/CD and Docker Deployment

## 1. Objective

Migrate the Conduit RealWorld application from AWS CodePipeline,
CodeBuild and CodeDeploy to GitHub Actions with secure OIDC
authentication, Docker container deployment and AWS Systems
Manager automation.

The migration was performed in the development environment
while preserving the existing application infrastructure.

## 2. Architecture

### Previous Architecture

GitHub -> CodePipeline -> CodeBuild -> CodeDeploy -> EC2/PM2

### Updated Architecture

Backend:

GitHub -> GitHub Actions -> Amazon ECR -> AWS SSM -> EC2/Docker

Frontend:

GitHub -> GitHub Actions -> Amazon S3 -> Amazon CloudFront

Supporting services:

- Amazon RDS PostgreSQL
- AWS Secrets Manager
- AWS Systems Manager Parameter Store
- Amazon CloudWatch
- Terraform remote state
- IAM and GitHub OIDC authentication
- Nginx reverse proxy

## 3. GitHub Actions Workflows

### Backend Workflow

File: `.github/workflows/backend.yml`

The backend workflow performs:

1. Source code checkout.
2. Node.js runtime configuration.
3. Dependency installation.
4. Backend unit testing.
5. JavaScript syntax validation.
6. Docker image construction.
7. Non-root container validation.
8. AWS authentication using OIDC.
9. Immutable image publication to ECR.
10. SSM-based backend deployment.
11. Application health validation.

Docker images are tagged using the Git commit SHA.
Existing immutable images can be reused during workflow retries.

### Frontend Workflow

File: `.github/workflows/frontend.yml`

The frontend workflow performs:

1. Source code checkout.
2. Dependency installation.
3. Frontend unit testing.
4. Vite production build.
5. Build artifact validation.
6. AWS authentication using OIDC.
7. Frontend deployment to Amazon S3.
8. CloudFront cache invalidation.
9. Public application health validation.

## 4. Secure AWS Authentication

GitHub Actions uses OpenID Connect to assume an AWS IAM role
without storing long-lived AWS access keys in GitHub.

Security controls include:

- Repository-specific OIDC trust.
- Environment-specific IAM trust conditions.
- AWS account validation.
- Resource-scoped ECR permissions.
- Resource-scoped S3 permissions.
- CloudFront invalidation permissions.
- Restricted SSM deployment document permissions.
- Environment-specific application configuration.
- GitHub Actions pinned to commit SHAs.

Database credentials and JWT signing keys remain in
AWS Secrets Manager.

Non-sensitive application settings remain in SSM Parameter Store.

## 5. Docker Backend Deployment

The backend is deployed as a Docker container on the existing
development EC2 instance.

Container configuration includes:

- Non-root Node.js runtime.
- Loopback-only backend port binding.
- Memory and swap limits.
- Dropped Linux capabilities.
- No-new-privileges security option.
- Docker restart policy.
- CloudWatch logging.
- Git commit release labels.
- Immutable ECR image tags.

Nginx continues to proxy API requests to the backend container.

## 6. SSM Deployment Automation

Deployment script:

`scripts/deploy-container.sh`

Terraform configuration:

`terraform/ssm-deployment.tf`

The custom SSM document supports validation and deployment modes.

The deployment process:

1. Validates deployment prerequisites.
2. Retrieves application configuration from Parameter Store.
3. Retrieves credentials from Secrets Manager.
4. Authenticates to ECR.
5. Pulls the requested container image.
6. Performs database migrations.
7. Preserves the previous application container when available.
8. Launches the replacement container.
9. Performs backend health checks.
10. Restores the previous container if deployment fails.

Temporary environment and Docker authentication files are
removed after deployment.

## 7. Rollback Validation

### Manual Rollback

The application was successfully rolled back to the Phase 8
container image and subsequently restored to the Phase 9 release.

Application health was verified after both operations.

### Automatic Rollback

A temporary copy of the deployment script was modified to
simulate a container startup failure.

The controlled test returned exit code 97.

The deployment failure handler:

- Detected the simulated failure.
- Restored the previous backend container.
- Confirmed application recovery.
- Preserved the original container identity.
- Restored a healthy backend API.

The permanent deployment script was not modified by the test.

Database migration reversal is not included in the automatic
container rollback process.

## 8. EC2 Reboot Validation

The development EC2 instance was rebooted to validate service
and container persistence.

Validation confirmed:

- Docker service restarted successfully.
- Nginx service restarted successfully.
- CloudWatch Agent remained operational.
- The backend container restarted automatically.
- Backend API remained healthy.
- Frontend returned HTTP 200 after recovery.
- No failed systemd units were reported.

## 9. Legacy CI/CD Retirement

The previously deployed AWS CI/CD infrastructure was removed
through reviewed Terraform plans.

| Cleanup category | Resources destroyed |
|---|---:|
| Legacy CI/CD services and IAM resources | 16 |
| Legacy artifact storage and build logs | 8 |
| Total | 24 |

Removed resources included:

- AWS CodePipeline pipelines.
- AWS CodeBuild projects.
- AWS CodeDeploy application and deployment group.
- Legacy GitHub connection.
- Dedicated pipeline IAM roles and policies.
- Legacy pipeline artifact bucket.
- Legacy CodeBuild CloudWatch log groups.

The following active resources were preserved:

- EC2 instance.
- RDS database.
- Frontend S3 bucket.
- CloudFront distribution.
- ECR repository.
- GitHub Actions OIDC provider and role.
- SSM deployment document.
- Application monitoring resources.

Post-cleanup application health and Terraform zero drift
were successfully verified.

## 10. Docker EC2 Bootstrap

Terraform bootstrap template:

`terraform/templates/user_data.sh.tftpl`

The updated template prepares future EC2 instances with:

- Docker Engine.
- Containerd.
- AWS CLI.
- Nginx.
- CloudWatch Agent.
- Systems Manager Agent validation.
- Persistent swap configuration.

Legacy host-level Node.js, PM2 and CodeDeploy installation
steps were removed from the bootstrap template.

The existing EC2 instance was preserved using Terraform
user-data change protection.

The template passed Bash syntax and Terraform validation.
Fresh-instance provisioning was not tested to avoid additional
AWS infrastructure costs.

## 11. Multi-Environment Deployment

| Configuration | Development | Production |
|---|---|---|
| Git branch | develop | main |
| GitHub environment | dev | prod |
| Authentication | OIDC | OIDC |
| Infrastructure | Existing | Not provisioned during Phase 9 |
| Deployment | Supported | Disabled |

Production safeguards include:

- Repository-level ENABLE_PROD_RELEASE flag set to false.
- Production environment restricted to the main branch.
- Production backend deployment gate set to false.
- Production frontend deployment gate set to false.
- No production AWS role secret configured.

Production workflow configuration was prepared but not
executed against live production infrastructure.

## 12. Validation Results

| Validation | Result |
|---|---|
| Terraform configuration | Passed |
| Backend GitHub Actions deployment | Passed |
| Frontend GitHub Actions deployment | Passed |
| OIDC authentication | Passed |
| ECR image publication and retrieval | Passed |
| Docker container runtime | Passed |
| RDS connectivity | Passed |
| CloudWatch application logging | Passed |
| EC2 reboot persistence | Passed |
| Manual rollback | Passed |
| Automatic rollback | Passed |
| Legacy CI/CD service retirement | Passed |
| Legacy storage retirement | Passed |
| Post-cleanup Terraform drift check | No changes |
| Backend workflow YAML syntax | Passed |
| Frontend workflow YAML syntax | Passed |
| Production deployment safeguards | Configured |

Initial successful GitHub Actions deployment runs:

- Backend: 49254046698
- Frontend: 49254046687

Post-merge revalidation of the updated multi-environment
workflows remains pending at the time of this documentation.

## 13. Security Findings and Limitations

ECR image scanning and vulnerability remediation were performed
during the Docker migration.

The Debian 13-based image reduced the reported high-severity
findings from eight to five, and medium-severity findings
from nine to two.

The remaining findings require further remediation and review
before enabling production deployment.

The development implementation retains the following limitations:

- A single EC2 instance is used.
- Container switchover can cause brief application downtime.
- Database migrations are not automatically reversed.
- Fresh-instance bootstrap execution has not been tested.
- Live production deployment has not been tested.
- Image vulnerability findings are not automatically enforced
&#x20; as a deployment-blocking policy.

## 14. Cost Management

Phase 9 reused the existing development infrastructure.

Twenty-four obsolete Terraform-managed resources were removed.

Production deployment remained disabled, and no additional
production AWS infrastructure was provisioned during this phase.

## 15. Evidence

Validation screenshots are stored in:

`../screenshots/`

All Phase 9 evidence files use the `phase9-` filename prefix.

## 16. Conclusion

The Conduit application was successfully migrated from the
legacy AWS CI/CD stack to GitHub Actions using OIDC, Amazon ECR,
Docker and AWS Systems Manager.

Development deployments, container recovery, monitoring and
infrastructure cleanup were validated successfully.

Production support was configured with deployment safeguards
and remains disabled pending further security review and
explicit provisioning approval.


## 17. Final Post-Merge Validation

Final validation was completed on December 15, 2026,
following the successful merge of pull request #28
into the develop branch.

### Release Information

- Merge commit: `4d5294a0e4662a8a01c47f1f937b29fdfeebe097`
- Backend GitHub Actions run: `49476014541`
- Frontend GitHub Actions run: `49476014531`
- Backend workflow status: Succeeded
- Frontend workflow status: Succeeded
- Trigger: Automatic push to develop
- Deployment environment: dev

Both workflows completed successfully after the retirement
of the legacy AWS CI/CD infrastructure.

### Final Docker Deployment

- Container name: conduit-api
- Container health: healthy
- Restart policy: unless-stopped
- Runtime user: node (UID 1000)
- Backend port: 127.0.0.1:3001
- Previous release retained as conduit-api-rollback
- Docker service: active
- Nginx service: active
- CloudWatch agent: active
- Failed system services: 0

The active Docker container was verified against the
merged GitHub commit.

### Final ECR Image

- Repository: conduit-realworld-dev-backend
- Image tag: `4d5294a0e4662a8a01c47f1f937b29fdfeebe097`
- Image digest: `sha256:f522168d36e3ea3d12126741f6b3dcd1df9e276f73385ed495620727a129a600`
- Image size: 98,328,331 bytes
- Scan status: COMPLETE

| Severity | Findings |
|---|---:|
| Critical | 0 reported |
| High | 5 |
| Medium | 2 |
| Undefined | 2 |

The remaining HIGH findings are associated with the
base operating system packages perl and util-linux.

These findings remain outstanding and require further
review and remediation before production deployment.

### Final Infrastructure and Application Validation

| Validation | Result |
|---|---|
| Terraform workspace | dev |
| Terraform configuration | Valid |
| Terraform plan | No changes |
| Terraform plan exit code | 0 |
| Frontend availability | HTTP 200 |
| Backend API | Healthy |
| Legacy CI/CD resources retired | 24 |
| Development deployment | Enabled |
| Production deployment | Disabled |

### Final Validation Evidence

1. [GitHub Actions deployment](../screenshots/phase9-final-github-actions-deployment.png)
2. [ECR image and vulnerability scan](../screenshots/phase9-final-ecr-scan.png)
3. [Live Docker container validation](../screenshots/phase9-final-container-validation.png)
4. [Terraform zero-drift validation](../screenshots/phase9-terraform-no-changes.png)

### Completion Status

Phase 9 is complete for the development environment.

GitHub Actions has successfully replaced AWS CodePipeline,
CodeBuild and CodeDeploy. The backend is deployed through
Amazon ECR, AWS Systems Manager and Docker, while the
frontend is deployed through Amazon S3 and CloudFront.

The existing application infrastructure remains healthy,
with no Terraform configuration drift detected.

Production deployment remains disabled. Outstanding image
vulnerabilities and fresh-instance bootstrap testing remain
documented limitations. Container rollback does not reverse
database migrations, and single-instance deployment can
involve temporary downtime.
