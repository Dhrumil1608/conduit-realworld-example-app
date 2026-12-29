\# Phase 13 - FinOps and AWS Cost Optimization



\## Objective



Reduce AWS operating expenditure while preserving application

functionality, infrastructure integrity and deployment capabilities.



\## Implementation Date



28-29 December 2026



\## Cost Analysis



\- Previous estimated monthly expenditure: $61.50

\- Optimized estimated monthly expenditure: $31.94

\- Projected monthly savings: $29.56

\- Projected cost reduction: 48.1%

\- Annualized potential savings: $354.72



Actual savings remain subject to billing verification.



\## Automated Resource Scheduling



Implemented Terraform-managed EventBridge Scheduler

configurations for development and production EC2 and RDS.



\- Monday to Thursday: 10:00 AM to 7:00 PM IST

\- Friday: 10:00 AM to 6:30 PM IST

\- Saturday and Sunday: stopped

\- Total enabled schedules: 16

\- Scheduled weekly downtime: 73.5%



CloudTrail confirmed successful automatic shutdown on

28 December and startup on 29 December 2026.



All eight expected API requests completed without reported errors.

Both applications subsequently returned valid API responses.



\## Resource Utilization



| Resource | Average CPU | Peak CPU | Average Memory |

|---|---:|---:|---:|

| Dev EC2 | 2.97% | 53.08% | 25.35% |

| Prod EC2 | 1.40% | 25.45% | 29.04% |

| Dev RDS | 4.47% | 60.29% | N/A |

| Prod RDS | 4.49% | 51.12% | N/A |



Metrics are based on available CloudWatch measurements

within the preceding 14-day query window.



\## Rightsizing Assessment



Existing EC2 and RDS configurations were retained based

on CPU utilization, memory requirements, workload peaks

and application availability considerations.



No chargeable surplus CPU credits were reported during

the assessed period.



\## Unused Resource Identification



The Mumbai region audit identified:



\- Zero unattached EBS volumes

\- Zero unassociated Elastic IP addresses

\- Zero owned EBS snapshots

\- Zero manual RDS snapshots

\- Zero active NAT gateways

\- Zero paid interface VPC endpoints



No resource deletion was required.



\## Storage Optimization



Existing ECR lifecycle policies retain the latest five images.



Existing CloudWatch log retention and database backup

retention policies were reviewed and retained.



\## Cost Allocation Tags



Activated and verified:



\- Project

\- Environment

\- Owner

\- ManagedBy



\## Budget Governance



Updated the existing Terraform-managed account-wide budget

to $35 per month, excluding AWS credits.



Configured notifications:



\- 50% actual expenditure

\- 75% actual expenditure

\- 90% actual expenditure

\- 100% actual expenditure

\- 100% forecasted expenditure



The budget is an alerting mechanism, not a spending cap.

All five notification configurations were verified.

Notification delivery was not independently tested.



\## Terraform Validation



Budget optimization result:



\- Resources added: 0

\- Resources changed: 1

\- Resources destroyed: 0



Development Terraform validation passed.

Post-optimization development plan exit code: 0.

No development infrastructure drift detected.



The last full production plan reported an unrelated

pending SNS email subscription. It was excluded from

the FinOps scheduling deployment.



\## Conclusion



FinOps implementation and technical assessment completed

without replacing existing application infrastructure.



Actual cost savings will be measured using subsequent

AWS billing data.

