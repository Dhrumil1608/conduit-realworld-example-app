\# Phase 7 – AWS Systems Manager Parameter Store



\## Objective



Separate non-sensitive application configuration from sensitive credentials and demonstrate Terraform-driven configuration updates without application source code changes.



\## Implementation



\- Created environment-specific SSM Parameter Store parameters using Terraform.

\- Used Standard-tier String parameters.

\- Retained database credentials and JWT signing keys in AWS Secrets Manager.

\- Configured EC2 IAM permissions for environment-specific parameter retrieval.

\- Added explicit cross-environment access restrictions.

\- Updated the backend deployment script to retrieve configuration from both AWS services.

\- Generated the backend .env file atomically with permissions set to 600.



\## Environment Configuration



| Parameter | Development | Production configuration |

|---|---|---|

| PORT | 3001 | 3001 |

| LOG\_LEVEL | debug | info |

| ENVIRONMENT | dev | prod |



Production configuration is defined but production infrastructure was not provisioned during Phase 7.



\## Security Validation



\- Development parameter retrieval succeeded.

\- Production parameter access was explicitly denied.

\- Production path access was explicitly denied.

\- Recursive parent and root path access was denied.

\- Sensitive credentials were not exposed during validation.



\## CI/CD Validation



\- Implementation pull request: #23.

\- Merge revision: 770bbe21d86c29dfbec9d4c81057e076489f6caf.

\- Backend execution: 85ab7eba-0778-402d-80d4-9f50c4fbf830.

\- Automatic trigger: WebhookV2.

\- Source, Build and Deploy stages succeeded.

\- Frontend pipeline execution remained unchanged.

\- Frontend HTTP status: 200.

\- Backend API remained healthy.



\## Dynamic Configuration Validation



1\. Changed LOG\_LEVEL from debug to info in dev.tfvars.

2\. Generated and applied a Terraform plan containing one parameter update.

3\. Verified the updated SSM parameter value and version.

4\. Retrieved the updated configuration using fetch-env.sh.

5\. Restarted the existing backend application using PM2.

6\. Verified the updated environment file and application health.

7\. Restored LOG\_LEVEL to debug.

8\. Performed final Terraform validation.



This demonstrates configuration delivery without application source code modification. Automatic runtime configuration reloading and application-level logging behaviour were not implemented.



\## Infrastructure and Cost Management



\- Existing EC2, RDS, CloudFront and CI/CD infrastructure preserved.

\- No production resources provisioned.

\- No advanced-tier parameters created.

\- Parameter Store high-throughput mode was not enabled.



\## Validation Evidence



1\. \[SSM parameters](../screenshots/phase7-ssm-parameters.png)

2\. \[EC2 parameter retrieval](../screenshots/phase7-ec2-parameter-retrieval.png)

3\. \[IAM environment isolation](../screenshots/phase7-iam-isolation.png)

4\. \[Backend pipeline success](../screenshots/phase7-backend-pipeline-success.png)

5\. \[Runtime environment validation](../screenshots/phase7-env-validation.png)

6\. \[Dynamic parameter change](../screenshots/phase7-parameter-change-validation.png)

7\. \[Final Terraform zero-drift validation](../screenshots/phase7-terraform-no-changes.png)



\## Completion



Phase 7 implementation and practical validation completed on December 10, 2026.
