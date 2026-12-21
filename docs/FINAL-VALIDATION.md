# AWS DevOps Capstone - Final Validation Report

## 1. Project Information

| Attribute | Details |
|---|---|
| Project | Conduit RealWorld Example App |
| Author | Dhrumil Shah |
| Validation Date | 21 December 2026 |
| Cloud Provider | Amazon Web Services |
| AWS Region | ap-south-1 (Mumbai) |
| Infrastructure as Code | Terraform |
| CI/CD | GitHub Actions |
| Container Registry | Amazon ECR |
| Container Runtime | Docker |
| Database | Amazon RDS PostgreSQL |
| Repository | https://github.com/Dhrumil1608/conduit-realworld-example-app |
| Development URL | https://d33aduqc9lwofj.cloudfront.net/ |
| Development API | https://d33aduqc9lwofj.cloudfront.net/api/tags |

This report records the final pre-merge validation of the development environment, infrastructure, application, security controls, documentation and cost optimization.

## 2. Capstone Phase Summary

| Phase | Implementation | Status |
|---|---|---|
| 1 | AWS foundation and VPC networking | Completed |
| 2 | Application and database infrastructure | Completed |
| 3 | AWS CI/CD implementation and rollback | Completed; subsequently replaced |
| 4 | Monitoring and security | Completed |
| 5 | Development and production environments | Historically validated |
| 6 | Custom domain and HTTPS | Partially completed |
| 7 | SSM Parameter Store integration | Completed |
| 8 | Docker and Amazon ECR | Completed |
| 9 | GitHub Actions, OIDC and disabled legacy CI/CD | Completed |
| 10 | Terraform modularization | Completed |
| 11 | AWS cost optimization | Completed |
| 11 Addendum | Automated weekend scheduling | Completed |
| 12 | VPC endpoints | Completed |

Production infrastructure was previously validated and removed to minimize recurring AWS costs.

CloudFront viewer HTTPS is operational. A custom domain, custom certificate configuration and origin TLS remain outstanding.

## 3. Terraform Infrastructure

The final architecture contains the following 14 reusable Terraform modules:

1\. Networking

2\. Security groups

3\. Compute

4\. Database

5\. Frontend

6\. IAM

7\. ECR

8\. Configuration

9\. GitHub Actions

10\. Monitoring

11\. Security

12\. Cost management

13\. Weekend scheduler

14\. VPC endpoints

During Phase 10, twelve modules were migrated using Terraform moved blocks without creating, modifying or destroying existing infrastructure resources.

The historical Phase 10 inventory contained 116 state entries, including 102 managed resources and 14 data sources. Later phases introduced additional resources.

### Final Terraform Validation

| Check | Result |
|---|---|
| Selected workspace | dev |
| Recursive formatting check | Passed |
| Terraform validation | Passed |
| Infrastructure drift | None |
| Plan detailed exit code | 0 |
| Terraform module count | 14 |

Terraform confirmed that the deployed development infrastructure matches its configuration.

![Terraform validation](../screenshots/final-terraform-validation.png)

## 4. AWS Infrastructure Health

| Resource | Configuration | Status |
|---|---|---|
| EC2 | t2.micro, ap-south-1a | Running |
| RDS | db.t3.micro, ap-south-1b, Single-AZ | Available |
| S3 gateway endpoint | ap-south-1 | Available |
| EC2 start schedule | Monday, 10:00 IST | Enabled |
| EC2 stop schedule | Friday, 18:30 IST | Enabled |
| RDS start schedule | Monday, 10:00 IST | Enabled |
| RDS stop schedule | Friday, 18:30 IST | Enabled |

The optional Secrets Manager interface endpoint was successfully tested using private DNS and CloudTrail verification, then removed to avoid recurring charges.

The S3 gateway endpoint remains active.

![AWS infrastructure health](../screenshots/final-aws-health.png)

## 5. Application Health

| Check | Result |
|---|---|
| Frontend HTTPS response | HTTP 200 |
| Backend API | Valid JSON response |
| PostgreSQL connectivity | Previously validated through application tests |
| Previous frontend CI/CD executions | Successful |
| Previous backend CI/CD executions | Successful |

Application availability is intentionally interrupted at the backend layer during scheduled weekend shutdowns.

![Application health](../screenshots/final-application-health.png)

## 6. Automated Regression Testing

| Test Suite | Passed | Failed |
|---|---:|---:|
| Backend | 13 | 0 |
| Frontend | 13 | 0 |
| Total | 26 | 0 |

The frontend production build completed successfully.

The compatible semver dependency patch was installed and verified without modifying the application dependency manifests.

Local tests were completed successfully. Execution of the updated workflows on the configured CI runtime remains a post-merge validation requirement.

![Regression tests](../screenshots/final-regression-tests.png)

## 7. Manual Application Acceptance Testing

All 13 manual functionality checks were confirmed by the project author against the development application.

| Test | Result |
|---|---|
| User registration | Pass |
| User login | Pass |
| View user profile | Pass |
| Logout and re-login | Pass |
| Create article | Pass |
| Locate article in global feed | Pass |
| View article | Pass |
| Edit article | Pass |
| Add comment | Pass |
| Favorite article | Pass |
| Unfavorite article | Pass |
| Data persistence after refresh | Pass |
| Data persistence after re-login | Pass |

These are user-confirmed manual tests, not an automated integration test suite.

Representative functionality and application health should be verified again after the final deployment.

![Application functionality](../screenshots/final-application-article.png)

## 8. Security Validation

Implemented security controls include:

- GitHub Actions authentication through AWS OIDC.

- Repository and environment-specific IAM trust conditions.

- Environment-specific AWS account validation.

- IAM permission restrictions.

- Private PostgreSQL database networking.

- Encrypted database storage.

- Encrypted EC2 storage.

- AWS Secrets Manager integration.

- SSM Parameter Store integration.

- Non-root backend container execution.

- Amazon ECR image scanning.

- CloudTrail auditing.

- Restricted security groups.

- DynamoDB Terraform state locking restored and validated with zero infrastructure drift.

- Historical Git secret scanning.

A Gitleaks historical scan examined 196 commits and reported no detected secrets.

Final staged changes and screenshot contents must be reviewed before publication.

![Git security validation](../screenshots/final-git-security.png)

### Dependency Security Audit

| Severity | Production Dependencies | All Dependencies |
|---|---:|---:|
| Informational | 0 | 0 |
| Low | 0 | 0 |
| Moderate | 2 | 7 |
| High | 0 | 0 |
| Critical | 0 | 0 |

The semver dependency was upgraded to version 7.8.6.

Before the compatible patch, three production and eight total moderate findings were reported.

Remaining moderate findings involve Sequelize, UUID and development tooling dependency chains.

Forced dependency remediation was not performed because the suggested changes could introduce breaking application changes.

These findings remain unresolved and should be addressed through a separately reviewed dependency upgrade.

![Dependency audit](../screenshots/final-dependency-audit.png)

## 9. Production Deployment Safeguards

| Configuration | Environment | Value |
|---|---|---|
| ENABLE_PROD_RELEASE | Repository | false |
| BACKEND_DEPLOY_ENABLED | Development | true |
| FRONTEND_DEPLOY_ENABLED | Development | true |
| BACKEND_DEPLOY_ENABLED | Production | false |
| FRONTEND_DEPLOY_ENABLED | Production | false |

The AWS_ACCOUNT_ID environment variable is configured for both environments.

Production deployment remains intentionally disabled to prevent unintended resource utilization and recurring costs.

![Production safeguards](../screenshots/final-production-safeguards.png)

## 10. Cost Optimization

Implemented cost optimization measures include:

- Standardized cost allocation tags.

- EC2 and RDS rightsizing assessment.

- AWS Compute Optimizer review.

- Reserved Instance pricing comparison.

- AWS Budgets validation.

- Trusted Advisor assessment.

- S3 lifecycle configuration review.

- Retention of legacy AWS CI/CD configuration with enable_codepipeline = false.

- Automated EC2 and RDS weekend scheduling.

- Removal of the billable Secrets Manager interface endpoint after validation.

### Estimated Weekend Scheduling Savings

| Metric | Estimated Value |
|---|---:|
| Weekly scheduled downtime | 63.5 hours |
| Compute-hour reduction | 37.8% |
| Monthly gross compute savings | USD 10.59 |
| Annual gross compute savings | USD 127.08 |

Estimates are based on the previously evaluated EC2 and RDS on-demand hourly rates.

Storage, backups, public IPv4, taxes and other continuing charges are not included in the compute savings estimate.

AWS Budgets provides financial monitoring and notifications but is not a spending cap.

For additional details, refer to [COST-REPORT.md](COST-REPORT.md).

## 11. Capstone Deliverable Assessment

| Deliverable | Status |
|---|---|
| Version-controlled application and infrastructure | Completed |
| Terraform reusable modules | Completed |
| Development application deployment | Completed |
| GitHub Actions CI/CD | Implemented; final workflow execution pending |
| OIDC-based AWS authentication | Implemented |
| Deployment and rollback procedures | Historically validated |
| Architecture documentation | Completed |
| Fresh AWS account deployment instructions | Documented; independent rebuild not confirmed |
| Manual application start and stop procedures | Documented |
| Application functionality testing | Passed |
| Final screenshot collection | Eight files present |
| Cost optimization report | Completed |
| Main branch synchronization | Pending final merge |
| Production availability during demonstration | Outstanding |
| Fresh production deployment using final architecture | Outstanding |
| Exact six-alert acceptance verification | Current retest outstanding |
| Custom domain and certificate renewal | Outstanding |
| HTTPS | CloudFront viewer HTTPS operational; origin TLS outstanding |

The original AWS CodePipeline, CodeBuild and CodeDeploy approach was replaced with GitHub Actions, Amazon ECR and AWS Systems Manager.

Historical implementation and validation evidence remains preserved in the repository.

## 12. Final Evidence Inventory

| Screenshot | File Present |
|---|---|
| final-regression-tests.png | Yes |
| final-terraform-validation.png | Yes |
| final-aws-health.png | Yes |
| final-application-health.png | Yes |
| final-dependency-audit.png | Yes |
| final-production-safeguards.png | Yes |
| final-application-article.png | Yes |
| final-git-security.png | Yes |

Screenshot contents must be reviewed for sensitive information before committing.

## 13. Final Release Checklist

- [x] Terraform formatting validation.

- [x] Terraform configuration validation.

- [x] Terraform zero-drift verification.

- [x] Development application health.

- [x] Automated regression tests.

- [x] Manual functionality tests.

- [x] Frontend production build.

- [x] Dependency security audit.

- [x] Production deployment safeguards.

- [x] Cost optimization validation.

- [x] Final screenshot collection.

- [ ] Final staged-content security review.

- [ ] Merge final submission into develop.

- [ ] Validate updated GitHub Actions executions.

- [ ] Verify application health after deployment.

- [ ] Verify architecture diagram rendering.

- [ ] Synchronize main branch.

## 14. Supporting Documentation

- [Architecture Guide](ARCHITECTURE.md)

- [Deployment Guide](DEPLOYMENT.md)

- [Terraform Infrastructure Guide](../terraform/README.md)

- [AWS Cost Optimization Report](COST-REPORT.md)

- [Phase 9 GitHub Actions](phase9-github-actions.md)

- [Phase 10 Terraform Modularization](phase10-terraform-modularization.md)

- [Phase 12 VPC Endpoints](phase12-vpc-endpoints.md)

## 15. Conclusion

The Conduit RealWorld development environment has been successfully implemented and validated using Terraform, Docker, Amazon ECR, AWS Systems Manager and GitHub Actions.

All 26 automated regression tests and 13 user-confirmed manual functionality tests passed.

Terraform reports zero infrastructure drift.

Security safeguards, cost monitoring and automated weekend scheduling remain operational.

The project is ready for final repository review and development release validation. Production availability, fresh production deployment, custom domain and certificate requirements, and the exact current six-alert acceptance checks remain outstanding.

## Final Infrastructure Update - 21 December 2026

- DynamoDB state locking restored in accordance with the original capstone requirements.
- Final production Terraform plan generated successfully with 67 planned additions.
- Production EC2 provisioning encountered AWS InsufficientInstanceCapacity for t2.micro.
- Partial production infrastructure was cleaned up to avoid unnecessary AWS charges.
- Terraform successfully destroyed 56 managed resources, with zero remaining production state entries.
- No production EC2 instances, RDS instances or RDS snapshots remain.
- Production secrets are scheduled for deletion using the configured recovery period.
- Development retained all 124 state entries and passed zero-drift validation with exit code 0.
- Development frontend returned HTTP 200 and the backend API returned valid JSON.
- Production deployment safeguards remain disabled.
- Phase 6 custom domain and HTTPS configuration remains deferred.
- Final production application deployment and validation remain outstanding.
- Legacy AWS CI/CD configuration has been restored as an optional disabled module. Development Terraform reports zero drift with all 124 existing state entries preserved. GitHub Actions remains the active deployment mechanism.

## Final Phase 10 Requirement Alignment

The Terraform architecture was reorganized into the six core modules
specified in the capstone, plus an account-baseline module for shared
account resources.

- Core modules: vpc, ec2, rds, s3-cloudfront, monitoring and cicd.
- Existing resource definitions preserved as nested modules.
- Module-address migration declarations: 14.
- Managed resource address migrations: 92.
- State entries before migration: 124.
- State entries after migration: 124.
- Resources added: 0.
- Resources changed: 0.
- Resources destroyed: 0.
- Original EC2 and RDS resources preserved.
- Application health checks passed.
- Terraform validation passed.
- Post-migration plan exit code: 0.

Historical migration declarations remain preserved.