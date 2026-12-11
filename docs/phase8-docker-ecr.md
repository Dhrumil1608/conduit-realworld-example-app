\# Phase 8 — Docker and Amazon ECR



\## 1. Objective



Containerize the Conduit backend application, validate local execution using Docker Compose, and securely store versioned container images in Amazon Elastic Container Registry (ECR).



\## 2. Implementation



\- Multi-stage Dockerfile using Node.js 22.

\- Debian slim base image.

\- Non-root container execution.

\- Docker health checks.

\- Docker Compose orchestration.

\- PostgreSQL 16 container with persistent storage.

\- Automated Sequelize database migrations.

\- Environment-based configuration.

\- Exclusion of sensitive environment files from Docker images.



\## 3. ECR Infrastructure



The private ECR repository was provisioned using Terraform in the development workspace.



\- Repository: `conduit-realworld-dev-backend`

\- Region: `ap-south-1`

\- Encryption: AES256

\- Image tag mutability: IMMUTABLE

\- Vulnerability scanning: Basic, scan on push

\- Lifecycle policy: Retain the latest five images

\- Force deletion: Disabled



Terraform provisioning completed successfully:



\- 2 resources added

\- 0 resources changed

\- 0 resources destroyed



\## 4. Container Image Versions



| Property | phase8-v1 | phase8-v2 |

|---|---|---|

| Base operating system | Debian 12 | Debian 13.8 |

| Runtime | Node.js 22 | Node.js 22 |

| Compressed size | 86.22 MB | 98.33 MB |

| Runtime user | node | node |

| Architecture | linux/amd64 | linux/amd64 |



\## 5. Vulnerability Remediation



The initial image was scanned using Amazon ECR Basic scanning. The Dockerfile was subsequently updated to use Debian 13 and available operating system package upgrades.



| Severity | Original image | Updated image |

|---|---:|---:|

| Critical | 0 | 0 |

| High | 8 | 5 |

| Medium | 9 | 2 |

| Low | 6 | 0 |

| Total | 23 | 7 |



The updated image achieved a 69.57% reduction in reported vulnerabilities and a 37.5% reduction in high-severity findings.



Five high-severity findings associated with Perl and util-linux remain unresolved. Future remediation requires reviewing vendor security advisories, applying available patches, rebuilding and rescanning the image.



The image is not considered vulnerability-free or approved for production solely on the basis of this scan.



\## 6. ECR Runtime Validation



The updated image was retrieved from Amazon ECR and executed locally using Docker Compose.



Validation confirmed:



\- Matching remote and local image digests.

\- Successful PostgreSQL startup.

\- Successful database migrations with exit code 0.

\- Healthy backend container.

\- Non-root runtime user with UID 1000.

\- Successful local API response.

\- Existing AWS application remained operational.



\## 7. Security and Cost Controls



\- Private image repository.

\- Encrypted image storage.

\- Immutable image tags.

\- Automatic image retention policy.

\- Non-root container execution.

\- Sensitive files excluded from Git and Docker images.

\- Local application exposed only on the loopback interface.

\- No additional EC2, RDS, ECS or EKS resources provisioned during this phase.



\## 8. Terraform Final Validation



Terraform configuration validation completed successfully.



The final development infrastructure plan reported no changes with exit code 0.



Both the ECR repository and lifecycle policy are managed through Terraform.



\## 9. Deployment Scope



Phase 8 validates backend containerization and ECR integration using local Docker Compose.



The existing AWS deployment continues to use EC2, Nginx, PM2, RDS and the previously implemented CI/CD pipelines.



No container-based cutover of the live AWS backend was performed.



\## 10. Validation Evidence



1\. \[Docker build success](../screenshots/phase8-docker-build-success.png)

2\. \[Local container validation](../screenshots/phase8-local-container-validation.png)

3\. \[ECR Terraform plan](../screenshots/phase8-ecr-terraform-plan.png)

4\. \[ECR repository configuration](../screenshots/phase8-ecr-repository.png)

5\. \[ECR image push](../screenshots/phase8-ecr-image-push.png)

6\. \[ECR vulnerability scan](../screenshots/phase8-ecr-image-scan.png)

7\. \[Vulnerability remediation](../screenshots/phase8-ecr-vulnerability-remediation.png)

8\. \[ECR image pull and runtime validation](../screenshots/phase8-ecr-image-pull-validation.png)

9\. \[Terraform zero-drift validation](../screenshots/phase8-terraform-no-changes.png)



\## 11. Conclusion



Phase 8 successfully implemented and validated backend Dockerization, private container image storage, vulnerability scanning, image versioning and local container execution while preserving the existing AWS development infrastructure.
