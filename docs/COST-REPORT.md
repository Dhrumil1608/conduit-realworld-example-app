# Phase 11 — AWS Cost Optimization Report

**Project:** Conduit RealWorld Example App
**Workspace:** dev
**Region:** ap-south-1 (Mumbai)
**Branch:** phase11/cost-optimization
**Analysis period:** 18 November–17 December 2026 (30 days, inclusive)
**Validation date:** 18 December 2026
**Currency:** USD

## 1. Executive summary

Phase 11 established consistent cost allocation tags, reviewed actual AWS costs and usage, assessed compute and database right-sizing, evaluated storage lifecycle policies, compared On-Demand and Reserved Instance pricing, and validated budget monitoring.

| Metric | Result |
|---|---:|
| 30-day account usage charges (before credits) | $27.91 |
| AWS credits applied | $27.91 |
| Account net cost (rounded) | $0.00 |
| Conduit-tagged costs before credits | $23.27 |
| Average daily account usage cost | $0.93 |
| Recent 30-day run-rate estimate | $35.64 |
| Monthly budget | $5.00 |
| December actual spend as reported by AWS Budgets | $21.386 |

Credits offset the reported usage charges; this is not a zero-cost architecture. The recent run rate is an extrapolation from the most recent seven days, not a Cost Explorer forecast. No reservations, new infrastructure, or instance resizing were purchased or performed during this phase.

## 2. Cost allocation and tagging

Terraform defines a consistent tagging convention:

| Tag | Value |
|---|---|
| Project | conduit-realworld |
| Environment | dev, prod, or account, as applicable |
| Owner | dhrumil |
| ManagedBy | Terraform |

The provider default tags and root EBS volume tags were updated. The initial tagging plan proposed 58 in-place updates; the apply completed with 57 changed, 0 added, 0 destroyed. The subsequent EBS tagging correction applied one in-place change, with no creations or destructions. The EC2 instance identity was retained. The final dev workspace plan reported no changes.

The regional AWS Resource Groups Tagging API returned 46 resources with the project tag and 46 matching the Owner tag; the query for project-tagged resources without the specified owner returned an empty list. This result covers resources returned by that API in ap-south-1, not every possible AWS resource type or region. The root EBS volume was separately confirmed in-use and tagged with all four standard keys.

Billing cost allocation tags Project, Environment, and Owner were already active. ManagedBy is used for resource governance; its billing activation was not established. Historical cost allocation can be incomplete where tags were missing or not yet reflected in billing.

## 3. Thirty-day cost analysis

### Method

AWS Cost Explorer CSV exports were used for account service costs, usage-type costs, charge types and project-filtered environment costs. The final gross exports covered 1 November–17 December; the daily rows were restricted to 18 November–17 December to align all figures to the same 30-day window. Credit charges were excluded from the gross breakdown (Unblended Cost); the separate charge-type export reconciled usage of $27.9083419281 against credits of $27.9083431995. The tiny negative residual rounds to $0.00. No additional tax charge was recorded in the gross export for the selected period.

### Account costs by service, excluding credits

| Service | Cost | Share |
|---|---:|---:|
| Amazon RDS | $14.85 | 53.20% |
| EC2 Instances | $7.51 | 26.92% |
| Amazon VPC | $3.36 | 12.04% |
| EC2 Other | $1.52 | 5.43% |
| Secrets Manager | $0.61 | 2.18% |
| Amazon S3 | $0.06 | 0.20% |
| Remaining services | $0.01 | 0.02% |
| **Total (unrounded values summed)** | **$27.91** | **100%** |

RDS and EC2 instance charges account for approximately 80.1% of account-wide costs. Independently rounded rows may not sum exactly to the total.

### Account costs by usage type

| Usage type | Cost | Share |
|---|---:|---:|
| RDS db.t3.micro instance usage | $12.86 | 46.09% |
| EC2 t2.micro instance usage | $7.51 | 26.92% |
| In-use public IPv4 | $3.04 | 10.88% |
| RDS gp2 storage | $1.99 | 7.12% |
| EBS gp3 storage | $1.52 | 5.43% |
| Secrets Manager secrets | $0.60 | 2.16% |
| Idle public IPv4 | $0.32 | 1.15% |
| Remaining usage | $0.07 | 0.25% |

All major usage types listed above were in ap-south-1. The idle IPv4 charge is historical; the final inventory shows one associated Elastic IP and no unattached EBS volumes or available NAT gateways in the region.

### Project cost by environment

The Cost Explorer project-filtered report used Project=conduit-realworld, grouped by Environment, excluding credits.

| Environment | Cost | Share of project-tagged cost |
|---|---:|---:|
| dev | $22.42 | 96.37% |
| prod | $0.85 | 3.63% |
| **Total** | **$23.27** | **100%** |

The $4.64 difference from the account total includes costs outside the project filter, potentially including untagged or historically unallocated charges. The historical prod charge does not imply a currently running production environment.

### Spending trend

- 1–17 December account usage cost: $21.386205 (consistent with the budget's $21.386 actual spend).
- Last seven days of the reporting window: $8.315660.
- Recent daily rate: $1.187951.
- Illustrative 30-day projection: $35.64, before credits and assuming unchanged spending.

## 4. EC2 right-sizing

Current configuration: t2.micro, Ubuntu, 20 GiB encrypted gp3 root storage.

| Metric (14-day review) | Observation |
|---|---:|
| Average CPU | 2.61% |
| Peak CPU | 84.50% |
| Peak memory utilization (11 days of available memory data) | 39.50% |
| Minimum CPU credit balance | 142.78 |

Compute Optimizer classified the instance as under-provisioned because of EBS throughput, despite over-provisioning signals for CPU, memory, EBS IOPS and network bandwidth. The classification therefore does not justify downsizing on CPU average alone.

| Alternative | Estimated monthly savings | Assessment |
|---|---:|---|
| t3.nano | $4.964 (54.844%) | Projected peak memory utilization around 79%; limited headroom. Not selected. |
| t3.micro | $0.876 (9.673%) | Projected peak memory 39.50%, CPU 51.44%; candidate for a future controlled migration. |

Decision: retain t2.micro now. Consider t3.micro after investigating EBS throughput and validating application performance, compatibility, memory and burst-credit behavior. Savings are Compute Optimizer estimates, not realized savings. A resize would require a controlled maintenance window.

## 5. RDS right-sizing

Current configuration: PostgreSQL, db.t3.micro, Single-AZ, 20 GiB gp2, private and encrypted.

| Metric (review period) | Observation |
|---|---:|
| Average CPU | 4.19% |
| Peak CPU | 32.33% |
| Average freeable memory | 213.29 MiB |
| Minimum freeable memory | 183.77 MiB |
| Maximum observed database connections | 5 |
| Peak reported memory utilization | 82.05% |

Compute Optimizer assessed both the database instance and storage as Optimized. The evaluated 20 GiB gp3 alternative had estimated savings of $0.00 per month.

Decision: retain the existing instance and storage. Low CPU alone is not enough reason to reduce memory or change storage. Avoid routine changes that offer no measurable cost benefit.

## 6. On-Demand vs Reserved Instance analysis

AWS Price List API results were retrieved on 18 December 2026 for Linux shared-tenancy EC2 and Single-AZ PostgreSQL RDS in ap-south-1. Comparison uses 730 hours per month (8,760 hours per year), one instance of each type, and one-year No Upfront reservations (standard EC2 offering).

| Resource | On-Demand $/hour | Reserved $/hour | On-Demand $/month | Reserved $/month | Monthly savings | Savings |
|---|---:|---:|---:|---:|---:|---:|
| EC2 t2.micro | 0.0124 | 0.0077 | 9.05 | 5.62 | 3.43 | 37.90% |
| RDS db.t3.micro | 0.0260 | 0.0206 | 18.98 | 15.04 | 3.94 | 20.77% |
| **Combined** | **0.0384** | **0.0283** | **28.03** | **20.66** | **7.37** | **26.30%** |

Estimated annual savings: $88.48, assuming eligible usage throughout the term. These figures cover eligible instance-compute charges only, not EBS/RDS storage, networking, public IPv4 addresses, taxes or other AWS services.

The active EC2 and RDS reservation inventories both returned empty lists. Decision: retain On-Demand pricing. The learning environment is temporary and may be destroyed after validation. No Upfront does not mean no commitment; a reservation would create an ongoing financial obligation. No reservation or Savings Plan was purchased in Phase 11.

## 7. S3 lifecycle and storage assessment

| Bucket purpose | Existing configuration / inventory | Decision |
|---|---|---|
| CloudTrail logs | 90-day expiration; 9,516 objects, 16,559,037 bytes (15.79 MiB), average object size approximately 1.70 KiB | Retain existing lifecycle. |
| Terraform remote state | Versioning enabled; 69 state versions including 67 noncurrent versions, 14,120,113 noncurrent bytes (13.47 MiB); no lifecycle expiration observed | Retain recovery history. |

The CloudTrail object inventory is small in total bytes but consists of many small objects. As an illustrative estimate, even eliminating the entire current log storage charge at an assumed $0.025 per GB-month would save less than $0.001/month (storage only). The corresponding upper-bound estimate for noncurrent state bytes is also less than $0.001/month under the same assumption. These are modeling assumptions, not retrieved S3 tariff quotes. Transition requests, minimum storage durations, small-object minimum size rules and recovery requirements can outweigh the savings. The actual S3 service cost, including requests, was approximately $0.06 across 30 days.

Decision: no new S3 lifecycle transition or state expiration rule. Preserve the existing 90-day audit log policy and versioned Terraform recovery capability. Revisit at material storage growth and after defining a recovery retention policy.

## 8. Budget and Trusted Advisor

The monthly budget conduit-realworld-monthly-budget is $5.00 USD and excludes credits (IncludeCredit=false). An actual-spend notification is configured at 80% ($4.00); the notification was in ALARM and actual spend was $21.386 (427.72% of budget). Forecasted spend was not available. This budget monitors underlying usage expenditure, not just the bill after credits, and does not cap or automatically stop expenditure.

Trusted Advisor's downloaded all-checks workbook contained 57 available checks. All exported checks reported status ok and zero flagged resources. The exported checks included selected service quotas, S3 permissions, public snapshot checks, security-group checks and root MFA. The limited check set does not establish that every possible Trusted Advisor cost or security check passed; checks with zero processed resources should not be interpreted as a positive test of every resource. Comprehensive cost optimization checks were not available in the exported set. No paid support upgrade was undertaken; Compute Optimizer, CloudWatch and Cost Explorer supplied the additional cost analysis.

## 9. Final infrastructure validation

| Check | Result |
|---|---|
| Terraform workspace | dev |
| Running EC2 inventory | One t2.micro in ap-south-1 |
| RDS inventory | One available db.t3.micro, Single-AZ, 20 GiB gp2 |
| Elastic IP | One, associated with the running app instance |
| Available/unattached EBS volumes | None in ap-south-1 |
| Available NAT gateways | None in ap-south-1 |
| Terraform recursive formatting | No formatting differences reported |
| Terraform validate | Success |
| Terraform plan | No changes; detailed exit code 0 |
| Frontend | HTTP 200 |
| Backend /api/tags | Successful JSON response |
| Git diff --check | No whitespace errors |

No additional infrastructure was provisioned during the tagging changes, and no resources were destroyed. Final application checks validate the tested HTTP endpoints, not every application feature.

## 10. Conclusions and next actions

- Keep consistent project, environment, owner and management tags on supported resources.
- Preserve existing architecture and the $5 usage-based budget, with ALARM status documented.
- Monitor actual usage and credit expiry; credit balance and expiry were not established in this report.
- Reassess recurring costs before keeping the temporary development environment running long-term.
- Retain On-Demand, existing database sizing and recovery policies.
- Consider a controlled t3.micro migration only if justified by additional performance testing and lifecycle plans.
- Avoid presenting modeled savings as actual cost reductions. Phase 11 implemented tagging and governance; no compute, storage-class or reservation changes were made to realize the modeled savings.
- Complete screenshot evidence and review the staged diff before creating or merging a pull request.

## 11. Evidence to capture

Save the following screenshots under the repository's screenshots/ directory before the Phase 11 pull request. Use the actual console/CLI results; screenshots of billing exports should identify the date range, metric and filters. The original CSVs contain a longer range; the figures above use the 30-day subset. Do not commit raw billing exports, secrets, local tfvars, state or plan files.

| Screenshot filename | Evidence |
|---|---|
| phase11-cost-allocation-tags.png | Active Project, Environment and Owner cost allocation tags |
| phase11-cost-by-service.png | 30-day gross account service cost |
| phase11-cost-by-usage.png | 30-day gross account usage costs |
| phase11-cost-by-environment.png | Project-filtered gross cost grouped by environment |
| phase11-resource-tagging.png | Owner coverage and EBS tags |
| phase11-ec2-rightsizing.png | EC2 Compute Optimizer findings and alternatives |
| phase11-rds-rightsizing.png | RDS instance/storage optimization findings |
| phase11-reserved-pricing.png | On-Demand versus one-year No Upfront quotes |
| phase11-s3-lifecycle.png | CloudTrail lifecycle and Terraform state versioning |
| phase11-budget-validation.png | Budget limit, actual cost, exclusion of credits and ALARM |
| phase11-trusted-advisor.png | Available Trusted Advisor check results |
| phase11-final-validation.png | Regional resource inventory, Terraform zero drift and application health |

Evidence filenames are a proposed capture checklist, not a claim that the screenshots already exist.

## References

- AWS Cost Explorer: https://docs.aws.amazon.com/cost-management/latest/userguide/ce-exploring-data.html
- AWS Price List API: https://docs.aws.amazon.com/aws-cost-management/latest/APIReference/API_pricing_GetProducts.html
- AWS Trusted Advisor: https://docs.aws.amazon.com/awssupport/latest/user/get-started-with-aws-trusted-advisor.html
- Project evidence: Cost Explorer CSV exports, Compute Optimizer findings, CloudWatch metrics, Trusted Advisor workbook, AWS CLI pricing/inventory output, Terraform plan/apply logs and final health checks collected during Phase 11.

## 12. Automated weekend cost optimization

Implemented Terraform-managed Amazon EventBridge Scheduler

for the development EC2 and RDS instances.

| Configuration | Value |
|---|---|
| Automatic shutdown | Friday, 18:30 IST |
| Automatic startup | Monday, 10:00 IST |
| Time zone | Asia/Kolkata |
| Weekly scheduled downtime | 63.5 hours |
| Estimated compute cost reduction | 37.8% |
| Estimated monthly compute savings | $10.59 |
| Estimated annual compute savings | $127.08 |

IAM permissions are restricted to the development EC2

and RDS resources.

Storage, public IPv4 and Secrets Manager charges continue

during scheduled downtime.

### First automatic execution validation

| Operation | Actual execution time (IST) |
|---|---|
| EC2 shutdown | 18 December 2026, 18:30:17 |
| RDS shutdown | 18 December 2026, 18:30:25 |
| EC2 startup | 21 December 2026, 10:00:06 |
| RDS startup | 21 December 2026, 10:00:49 |
| Docker backend startup | 21 December 2026, 10:03:11 |

CloudTrail recorded all four scheduled API operations.

EC2 status checks passed, RDS became available, Docker recovered

automatically, no failed system services were detected, and

both frontend and backend health checks passed.

Terraform post-deployment validation confirmed zero

infrastructure drift.

The savings figures represent estimated compute cost reductions

based on hourly pricing and scheduled downtime. Actual

billing savings may differ.

### Evidence

- [Weekend scheduler configuration](../screenshots/phase11-weekend-scheduler-configuration.png)

- [Automatic execution validation](../screenshots/phase11-weekend-scheduler-execution.png)

- [Application recovery validation](../screenshots/phase11-weekend-scheduler-recovery.png)
