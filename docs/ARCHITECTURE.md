# AWS Architecture

Development is provisioned in ap-south-1. Production is configured but not currently provisioned. The following logical diagrams describe the current Terraform-managed architecture rather than implying that all services run inside the VPC.

## 1. Infrastructure and network

```mermaid
flowchart TB
    USER["Application users"] -->|"HTTPS"| CF["CloudFront"]
    CF -->|"Frontend"| S3["Private S3 frontend bucket"]
    subgraph REGION["AWS Mumbai region"]
        subgraph VPC["Development VPC - 10.0.0.0/16"]
            IGW["Internet gateway"]
            subgraph PUB["Public subnets across two AZs"]
                EC2["EC2 with Elastic IP"]
                NGINX["Nginx"]
                API["Docker - Express API :3001"]
                EC2 --> NGINX --> API
            end
            subgraph PRIVATE["Private subnets across two AZs"]
                DB["RDS PostgreSQL - Single AZ"]
            end
            API -->|"PostgreSQL :5432"| DB
            EP["S3 gateway endpoint"]
        end
        ECR["ECR"]
        SM["Secrets Manager"]
        PARAM["Parameter Store"]
        SSM["Systems Manager"]
        CW["CloudWatch"]
        EC2 -->|"Pull images"| ECR
        EC2 -->|"Read credentials"| SM
        EC2 -->|"Read settings"| PARAM
        SSM -->|"Run Command"| EC2
        EC2 -->|"Logs and metrics"| CW
        DB -->|"Metrics"| CW
    end
    CF -->|"/api/* - HTTP origin"| IGW --> EC2
    EC2 -.-> EP
    EP -.-> S3API["S3 service"]
    IAM["IAM instance role"] -.-> EC2
    TF["Terraform operator"] --> STATE["S3 remote state and lockfile"]
    TF -.-> REGION
```

Two public subnets and two private subnets span two Availability Zones. EC2 occupies one public subnet. The RDS subnet group spans both private subnets, while the database itself is Single-AZ. The diagram does not assume the current RDS AZ. Security groups restrict application and database access. The S3 gateway endpoint provides a route to S3, not a requirement for CloudFront frontend traffic. The optional Secrets Manager interface endpoint was validated and removed. No NAT Gateway is needed in this design. CloudFront viewer traffic uses HTTPS; its backend origin uses HTTP.

## 2. CI/CD

```mermaid
flowchart TB
    D["Developer"] --> R["GitHub repository"]
    R --> DEV["develop - dev environment"]
    R --> MAIN["main"]
    MAIN --> G{"Production release enabled?"}
    G -->|No| BLOCK["Deployment blocked"]
    G -->|Yes| PROD["prod environment and deployment gates"]
    DEV --> BE["Backend workflow"]
    DEV --> FE["Frontend workflow"]
    PROD -.-> BE
    PROD -.-> FE
    BE --> BT["Tests and Docker build"]
    BT --> BA["AWS OIDC and account check"]
    BA --> ECR["ECR - immutable SHA tag"]
    ECR --> SSM["SSM deployment command"]
    SSM --> MIG["Database migrations"]
    MIG --> CONT["Start container"]
    CONT --> HEALTH{"Healthy?"}
    HEALTH -->|Yes| OK["API verification"]
    HEALTH -->|No| RB["Restore previous container if available"]
    FE --> FT["Tests and Vite build"]
    FT --> FA["AWS OIDC and account check"]
    FA --> S3["S3 sync"]
    S3 --> CF["CloudFront invalidation"]
    CF --> FOK["Frontend health verification"]
```

Workflows run separately. Deployment roles are scoped to the exact repository and environment, and the expected AWS account is checked. Production release gates are enabled following successful production infrastructure validation. Container rollback does not reverse database migrations.

## 3. Monitoring, security and cost

```mermaid
flowchart LR
    EC2["EC2"] --> CW["CloudWatch"]
    RDS["RDS"] --> CW
    CW --> AL["Alarms"]
    ACT["AWS API activity"] --> CT["CloudTrail"]
    CT --> EV["EventBridge security rules"]
    AL --> SNS["SNS"]
    EV --> SNS
    BILL["AWS billing"] --> BUD["AWS Budgets"]
    BUD --> SNS
    SNS --> MAIL["Administrator email"]
    ECR["ECR"] --> SCAN["Image scan findings"]
    TAG["Resource tags"] --> CE["Cost Explorer"]
    EC2 -.-> CO["Compute Optimizer"]
    RDS -.-> CO
    SCH["EventBridge Scheduler"] --> STOP["Friday 18:30 IST"]
    SCH --> START["Monday 10:00 IST"]
    STOP -->|Stop| EC2
    STOP -->|Stop| RDS
    START -->|Start| EC2
    START -->|Start| RDS
```

Weekend schedules apply only to development. The S3 frontend and CloudFront remain available, while backend access is interrupted until EC2 and RDS recover.

## 4. Terraform modules

| Module | Responsibility |
|---|---|
| networking | VPC, subnets, routes and internet gateway |
| security_groups | Network access controls |
| compute | EC2, Elastic IP and bootstrap |
| database | RDS PostgreSQL |
| frontend | S3 and CloudFront |
| iam | EC2 IAM roles |
| ecr | Container repository and lifecycle |
| configuration | Parameter Store and Secrets Manager |
| github_actions | OIDC, deployment IAM and SSM deployment document |
| monitoring | CloudWatch and SNS |
| security | CloudTrail and security monitoring |
| cost_management | AWS Budgets |
| weekend_scheduler | Development weekend stop/start |
| vpc_endpoints | S3 and optional Secrets Manager endpoints |

Total: 14 reusable modules.

## 5. Environment separation

| Configuration | Development | Production |
|---|---|---|
| Branch | develop | main |
| GitHub environment | dev | prod |
| Terraform workspace | dev | prod |
| VPC CIDR | 10.0.0.0/16 | 10.20.0.0/16 (example) |
| Infrastructure | Provisioned | Provisioned |
| Deployment gates | Enabled | Enabled |
| Weekend scheduling | Enabled | Not applicable |
| Shared account resources | Managed | Reused |

## 6. Limitations

Single EC2 backend, Single-AZ RDS, planned weekend API downtime, HTTP backend origin, no custom domain, and both development and production currently provisioned. The optional paid interface endpoint is disabled.

See [Deployment Guide](DEPLOYMENT.md), [Terraform Infrastructure](../terraform/README.md), [Cost Report](COST-REPORT.md), and [VPC Endpoints](phase12-vpc-endpoints.md).
