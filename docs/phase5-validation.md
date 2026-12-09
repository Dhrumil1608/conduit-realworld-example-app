\# Phase 5 - Multi-Environment Infrastructure and Production Validation



\## Overview



Phase 5 implemented independent development and production environments using a shared Terraform configuration with separate workspaces, environment-specific variables and isolated infrastructure.



Validation completed on December 9, 2026.



\## Environment Architecture



| Component | Development | Production |

|---|---|---|

| Terraform workspace | dev | prod |

| GitHub source branch | develop | main |

| VPC CIDR | 10.0.0.0/16 | 10.20.0.0/16 |

| EC2 instance type | t2.micro | t2.micro |

| RDS instance class | db.t3.micro | db.t3.micro |

| Database | conduit-realworld-dev-db | conduit-realworld-prod-db |

| Secrets namespace | conduit/dev/ | conduit/prod/ |

| CloudWatch dashboard | Independent | Independent |

| SNS alerts | Independent | Independent |

| Backend pipeline | Independent | Independent |

| Frontend pipeline | Independent | Independent |



Production infrastructure was temporary and was removed after successful validation.



\## Terraform Workspace Safety



The following safety controls were implemented and tested:



\- Default workspace blocked.

\- Environment and workspace mismatch blocked.

\- Shared account-level resources restricted to the development workspace.

\- Independent Terraform state for development and production.

\- Environment-specific variable files.

\- Production-specific database protection and secret recovery settings.



Both negative workspace tests returned exit code 1 as expected.



\## Production Infrastructure Provisioning



Production Terraform apply completed successfully:



\- Resources added: 80

\- Resources changed: 0

\- Resources destroyed: 0



The production environment included EC2, VPC, private RDS, S3, CloudFront, IAM, Secrets Manager, CodePipeline, CodeBuild, CodeDeploy, CloudWatch and SNS.



Existing development infrastructure was preserved.



\## Automated EC2 Bootstrap



Fresh production EC2 bootstrap successfully configured:



\- Node.js 22

\- npm

\- PM2

\- Nginx

\- AWS CLI

\- PostgreSQL client

\- CodeDeploy Agent

\- CloudWatch Agent

\- Swap configuration



Cloud-init completed successfully.



\## Production CI/CD Validation



Implementation pull request: #20



Production release pull request: #21



Production release revision:



962e1f3bad5a54b0f7ee43b993056dab44fb6b20



Both production pipelines automatically executed following the develop-to-main release.



Backend execution:

b1097bf3-8329-42d3-bad9-62cb9ce128bc



Frontend execution:

19bb398c-5692-4784-bad7-e6d06446e0e1



Both pipelines succeeded. Development pipeline executions remained unchanged.



\## Application and Database Isolation



The production application was deployed and accessed successfully through CloudFront.



A production article was created using the application interface with production-specific tags.



Validation results:



\- Production article query returned one matching article.

\- Development article query returned zero matching articles.

\- Production tags were present.

\- Development tags remained empty.

\- Both application APIs responded successfully.



This demonstrated independent development and production application data.



\## Reboot Validation



The production EC2 instance was rebooted.



The following services recovered successfully:



\- Nginx

\- CodeDeploy Agent

\- CloudWatch Agent

\- PM2



PM2 automatically restored the conduit-api process.



The backend API responded successfully and production database records remained available.



No failed systemd units were reported.



\## Monitoring and Security



\- Independent development and production CloudWatch dashboards.

\- Independent CPU, memory and Nginx 5xx alarms.

\- Production SNS email subscription confirmed.

\- Shared account-level CloudTrail and security monitoring preserved.

\- Existing AWS Budget configuration preserved.



\## Terraform Drift Validation



Both environments were validated before production cleanup.



\- Terraform validation: successful.

\- Development plan: no changes.

\- Production plan: no changes.

\- Plan exit code: 0.



\## Production Cleanup



After successful production validation, the temporary production environment was removed to avoid unnecessary AWS costs.



Approved temporary cleanup settings:



\- RDS deletion protection disabled.

\- Final RDS snapshot skipped.

\- Production secret recovery period set to zero days.



Terraform destruction completed successfully:



\- Resources added: 0

\- Resources changed: 0

\- Resources destroyed: 80



Post-destruction verification confirmed:



\- Empty production Terraform state.

\- No remaining production EC2 instances.

\- No production RDS database.

\- No production VPC.

\- No production Elastic IP.

\- No production S3 buckets.

\- No production CloudFront distribution.

\- No production Secrets Manager secrets.

\- No production CloudWatch alarms.

\- No listed production RDS snapshots.



The production workspace and reusable Terraform configuration were retained for future phases.



\## Development Preservation



Following production cleanup:



\- Active Terraform workspace: dev

\- Development API: healthy

\- Terraform validation: successful

\- Terraform plan: no changes

\- Plan exit code: 0

\- CloudTrail logging: enabled

\- Development CPU alarm: OK

\- Development memory alarm: OK

\- Development Nginx 5xx alarm: OK



\## Screenshot Evidence



1\. \[Default workspace guard](../screenshots/phase5-guard-default-workspace-blocked.png)

2\. \[Environment mismatch guard](../screenshots/phase5-guard-environment-mismatch.png)

3\. \[Environment isolation](../screenshots/phase5-environment-isolation.png)

4\. \[Production Terraform plan](../screenshots/phase5-prod-terraform-plan.png)

5\. \[Production EC2 bootstrap](../screenshots/phase5-production-ec2-bootstrap.png)

6\. \[Database isolation](../screenshots/phase5-database-isolation.png)

7\. \[Environment monitoring](../screenshots/phase5-environment-monitoring.png)

8\. \[Production application health](../screenshots/phase5-production-application-health.png)

9\. \[Production pipelines](../screenshots/phase5-production-pipelines-success.png)

10\. \[Production reboot validation](../screenshots/phase5-production-reboot-validation.png)

11\. \[Production release PR](../screenshots/phase5-production-release-pr.png)

12\. \[Terraform final validation](../screenshots/phase5-terraform-final-validation.png)

13\. \[Production zero drift](../screenshots/phase5-prod-terraform-no-changes.png)

14\. \[Production cleanup](../screenshots/phase5-production-cleanup.png)



\## Conclusion



Phase 5 infrastructure implementation and technical validation completed successfully.



Independent development and production environments, automated deployments, workspace safeguards, database isolation, monitoring and reboot recovery were demonstrated.



Temporary production infrastructure was destroyed following validation. Development infrastructure and shared account-level resources remain operational.

