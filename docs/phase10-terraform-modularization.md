\# Phase 10 - Terraform Modularization and Infrastructure Refactoring



\## 1. Overview



Phase 10 restructures the existing Conduit RealWorld AWS infrastructure

into reusable Terraform modules without recreating existing cloud

resources or changing application deployment behavior.



The infrastructure was migrated incrementally in the development

workspace using declarative Terraform moved blocks, reviewed execution

plans, private state backups and post-migration validation.



Completion date: 17 December 2026



\## 2. Objectives



\- Convert the existing Terraform configuration into reusable child modules.

\- Improve infrastructure maintainability and separation of responsibilities.

\- Establish explicit module input and output interfaces.

\- Preserve existing AWS resource identities.

\- Preserve database credentials and application secrets.

\- Maintain GitHub Actions deployment functionality.

\- Preserve security, monitoring and budget configurations.

\- Maintain environment isolation and workspace safeguards.

\- Complete migration without infrastructure additions, modifications or deletions.

\- Confirm final Terraform zero drift.



\## 3. Technology Stack



| Technology | Purpose |

|---|---|

| Terraform | Infrastructure as Code |

| AWS Provider | AWS resource management |

| Random Provider | Password and secret generation |

| Amazon S3 | Remote Terraform state |

| Amazon DynamoDB | Existing Terraform state locking |

| AWS IAM | Infrastructure access management |

| GitHub | Version control |

| GitHub Actions | Application CI/CD |

| Windows CMD and PowerShell | Implementation and validation |



The existing Terraform provider versions and remote backend configuration

were retained during the modularization process.



\## 4. Terraform Directory Structure



```text

terraform/

├── main.tf

├── moved.tf

├── variables.tf

├── outputs.tf

├── locals.tf

├── providers.tf

├── versions.tf

├── workspace\_guard.tf

├── modules/

│   ├── networking/

│   ├── security\_groups/

│   ├── compute/

│   ├── database/

│   ├── frontend/

│   ├── iam/

│   ├── ecr/

│   ├── configuration/

│   ├── github\_actions/

│   ├── monitoring/

│   ├── security/

│   └── cost\_management/

└── scripts/

```



Each child module contains Terraform resource definitions, input

variables, output values and provider requirements as appropriate.



The root module remains responsible for environment configuration,

provider configuration, module composition and workspace protection.



\## 5. Module Responsibilities



| Module | Responsibility | State Entries |

|---|---|---:|

| networking | VPC, subnets, internet gateway and routing | 12 |

| security\_groups | EC2 and RDS network access controls | 3 |

| compute | EC2 instance, Elastic IP and bootstrap configuration | 4 |

| database | PostgreSQL RDS, subnet group, parameter group and password | 4 |

| frontend | S3 frontend hosting and CloudFront distribution | 10 |

| iam | EC2 IAM role, instance profile and access policies | 11 |

| ecr | Container image repository and lifecycle management | 2 |

| configuration | SSM Parameter Store and Secrets Manager | 8 |

| github\_actions | GitHub OIDC, deployment IAM and SSM deployment document | 8 |

| monitoring | CloudWatch logs, alarms, dashboard and SNS notifications | 17 |

| security | CloudTrail, audit logging and security event monitoring | 33 |

| cost\_management | AWS monthly budget and notifications | 1 |

| Total | | 113 |



The state entry counts include managed resources and data sources.



\## 6. Modular Architecture



```mermaid

flowchart TD

&#x20;   ROOT\[Root Terraform Module]



&#x20;   ROOT --> NET\[Networking]

&#x20;   ROOT --> SG\[Security Groups]

&#x20;   ROOT --> COMPUTE\[Compute]

&#x20;   ROOT --> DB\[Database]

&#x20;   ROOT --> FRONT\[Frontend]

&#x20;   ROOT --> IAM\[IAM]

&#x20;   ROOT --> ECR\[ECR]

&#x20;   ROOT --> CONFIG\[Configuration]

&#x20;   ROOT --> GHA\[GitHub Actions]

&#x20;   ROOT --> MON\[Monitoring]

&#x20;   ROOT --> SEC\[Security]

&#x20;   ROOT --> COST\[Cost Management]



&#x20;   NET --> SG

&#x20;   NET --> COMPUTE

&#x20;   NET --> DB

&#x20;   SG --> COMPUTE

&#x20;   SG --> DB

&#x20;   DB --> CONFIG

&#x20;   IAM --> COMPUTE

&#x20;   ECR --> GHA

&#x20;   COMPUTE --> FRONT

&#x20;   MON --> SEC

&#x20;   MON --> COST

```



The diagram represents the logical infrastructure relationships.

Actual Terraform dependencies are established through module inputs,

outputs and explicit dependencies where necessary.



\## 7. State Migration Strategy



Terraform moved blocks were used to associate existing resource state

addresses with their new child module addresses.



Example:



```hcl

moved {

&#x20; from = aws\_db\_instance.main

&#x20; to   = module.database.aws\_db\_instance.main

}



moved {

&#x20; from = random\_password.db

&#x20; to   = module.database.random\_password.db

}



moved {

&#x20; from = aws\_budgets\_budget.monthly

&#x20; to   = module.cost\_management.aws\_budgets\_budget.monthly

}

```



This approach allows Terraform to recognize resource address changes

without replacing the underlying infrastructure.



The migration declarations are retained in moved.tf to document the

state transition and support compatible state migrations.



\## 8. Incremental Migration Process



The following process was performed for each module:



1\. Verify the active development workspace and AWS account.

2\. Capture the existing infrastructure baseline.

3\. Move the relevant Terraform resource definitions into a child module.

4\. Define module inputs, outputs and provider requirements.

5\. Update root module references.

6\. Add the required Terraform moved blocks.

7\. Format and validate Terraform configuration.

8\. Generate a saved execution plan.

9\. Confirm that the plan contains no infrastructure additions, changes or deletions.

10\. Record the saved plan SHA256 checksum.

11\. Create a private Terraform state backup.

12\. Apply the reviewed saved plan.

13\. Verify the migrated state addresses.

14\. Compare the live infrastructure against its baseline.

15\. Run a fresh Terraform plan to confirm zero drift.

16\. Create a local Git checkpoint commit.



The process was repeated independently for all twelve modules.



\## 9. Migration Results



| Measurement | Before | After |

|---|---:|---:|

| Total Terraform state entries | 116 | 116 |

| Managed resource entries | 102 | 102 |

| Data source entries | 14 | 14 |



Final state distribution:



\- Child modules: 113 state entries.

\- Root module: 3 state entries.

\- Modularized state percentage: 97.41%.

\- State address inventory comparison: Passed.



The following entries were intentionally retained in the root module:



```text

data.aws\_caller\_identity.current

data.aws\_partition.current

terraform\_data.workspace\_guard

```



The root entries support shared account information and environment

protection.



The Terraform managed resource count includes non-AWS resources,

such as random passwords and the workspace guard.



\## 10. Module Migration Validation



| Module | Migration Plan | Apply | Zero Drift |

|---|---|---|---|

| Networking | PASS | PASS | PASS |

| Security Groups | PASS | PASS | PASS |

| Compute | PASS | PASS | PASS |

| Database | PASS | PASS | PASS |

| Frontend | PASS | PASS | PASS |

| IAM | PASS | PASS | PASS |

| ECR | PASS | PASS | PASS |

| Configuration | PASS | PASS | PASS |

| GitHub Actions | PASS | PASS | PASS |

| Monitoring | PASS | PASS | PASS |

| Security | PASS | PASS | PASS |

| Cost Management | PASS | PASS | PASS |



All 36 migration checks passed.



Each reviewed migration plan and apply reported:



```text

0 added, 0 changed, 0 destroyed.

```



Terraform state addresses were updated without requiring replacement of

the existing infrastructure.



\## 11. Infrastructure Preservation



The following existing infrastructure identifiers were verified before

and after migration:



| Infrastructure | Result |

|---|---|

| EC2 instance | Unchanged |

| VPC | Unchanged |

| RDS database identifier | Unchanged |

| RDS resource identity | Unchanged |

| CloudFront distribution | Unchanged |

| Frontend S3 bucket | Preserved |

| EC2 IAM role and instance profile | Preserved |

| ECR repository and images | Preserved |

| GitHub Actions deployment role | Preserved |

| SSM deployment document | Preserved |



Application health checks passed before and after migration.



No EC2 instance or RDS database replacement was required.



\## 12. Configuration and Secrets Preservation



The configuration module contains the existing Systems Manager

Parameter Store and Secrets Manager resources.



The following configuration values were retained:



\- ENVIRONMENT

\- LOG\_LEVEL

\- PORT



The existing database credentials and application JWT secret were

preserved through Terraform state migration.



Sensitive child-module outputs were used where required.



Database and application secret versions were verified without exposing

secret values.



No credential rotation was performed as part of this phase.



\## 13. GitHub Actions Preservation



The GitHub Actions module manages the existing:



\- GitHub OIDC identity provider.

\- GitHub Actions IAM deployment role.

\- Deployment permissions.

\- SSM deployment permissions.

\- SSM container deployment document.



The existing deployment document, IAM identities and trust

configuration were preserved.



Development frontend and backend deployment gates remain enabled.



Production deployment remains disabled.



No application source code deployment was required for the Terraform

module refactoring.



\## 14. Monitoring and Security Preservation



Existing monitoring infrastructure was retained, including:



\- CloudWatch log groups.

\- CloudWatch dashboard.

\- Application and infrastructure alarms.

\- SNS notification configuration.

\- EventBridge rules and targets.



All four CloudWatch metric alarms reported OK during final validation.



The existing multi-region CloudTrail account trail was preserved.



The security module also retains the existing audit storage configuration,

security event monitoring and access-denied alarm.



The AWS provider alias for global security events in us-east-1 was

preserved through explicit module provider configuration.



Baseline comparisons confirmed that the existing monitoring and

security configurations were retained.



\## 15. Cost Management Preservation



The existing AWS monthly budget was migrated into the cost\_management

module.



| Configuration | Value |

|---|---|

| Budget type | Monthly cost budget |

| Budget amount | USD 5 |

| Actual cost alert threshold | 80 percent |

| Notification configuration | Preserved |

| Subscribers | Preserved |



Budget, notification and subscriber baseline comparisons passed.



The budget provides cost notifications and is not a hard spending cap.



No additional AWS infrastructure was provisioned for this

modularization phase.



\## 16. State and Credential Protection



Private Terraform state backups were created before individual

migration operations.



The following files must remain outside source control:



\- Terraform state files.

\- Terraform state backups.

\- Saved Terraform execution plans.

\- Local environment files.

\- AWS credential files.

\- Private Terraform variable files.



Terraform state and saved plans can contain sensitive resource

information.



Only Terraform configuration, documentation and reviewed validation

screenshots are included in the Git repository.



\## 17. Final Validation



| Validation | Result |

|---|---|

| Terraform format check | PASS |

| Terraform validate | PASS |

| State address inventory comparison | PASS |

| Infrastructure identity verification | PASS |

| Monitoring baseline comparison | PASS |

| Security baseline comparison | PASS |

| Budget baseline comparison | PASS |

| SSM connectivity | Online |

| Frontend HTTP response | 200 |

| Backend API response | Successful |

| Previous GitHub Actions executions | Successful |

| Production deployment safeguards | Disabled |

| Git whitespace validation | PASS |

| Final Terraform plan | No changes |



The final Terraform plan returned exit code 0:



```text

No changes. Your infrastructure matches the configuration.



Terraform has compared your real infrastructure against your

configuration and found no differences, so no changes are needed.

```



\## 18. Validation Screenshots



\### Module Architecture



![Terraform module architecture](../screenshots/phase10-module-architecture.png)



\### State Migration Validation



![State migration validation](../screenshots/phase10-state-migration-validation.png)



\### Module Migration Results



![Module migration results](../screenshots/phase10-module-migration-results.png)



\### Infrastructure Preservation



![Infrastructure preservation](../screenshots/phase10-infrastructure-preservation.png)



\### Security, Monitoring and Cost Validation



![Security monitoring and cost validation](../screenshots/phase10-security-monitoring-cost-validation.png)



\### Application Health Validation



![Application health validation](../screenshots/phase10-application-health-validation.png)



\### Final Terraform Zero Drift



![Terraform zero drift validation](../screenshots/phase10-terraform-no-changes.png)



\## 19. Scope and Remaining Improvements



The migration was performed against the existing development workspace.



Production infrastructure was not provisioned or migrated.



The existing DynamoDB state locking deprecation warning is retained

for a separate remote backend modernization task.



Provider upgrades, application dependency upgrades and container

vulnerability remediation were not part of Phase 10.



The existing application architecture and deployment strategy remain

unchanged.



Health checks demonstrate application availability at the tested

validation points rather than a continuous uptime guarantee.



\## 20. Conclusion



Phase 10 successfully reorganized the existing Conduit RealWorld AWS

infrastructure into twelve reusable Terraform modules.



A total of 113 out of 116 Terraform state entries are now organized

within child modules, representing 97.41 percent modularization.



All twelve module migrations were applied successfully without

infrastructure additions, modifications or deletions.



Existing resource identities, configuration, secrets, deployment

permissions, monitoring, security policies and budget settings were

preserved.



The final development environment passed application health checks

and Terraform zero-drift validation.



Phase 10 technical implementation and validation are complete.
