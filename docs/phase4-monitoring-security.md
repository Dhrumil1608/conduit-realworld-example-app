\# Phase 4 — Monitoring, Security and Cost Management



\## Overview



Phase 4 extends the Conduit AWS development infrastructure with centralized monitoring, security auditing, automated notifications and cost management.



\- Environment: Development

\- AWS region: ap-south-1 (Mumbai)

\- Global security events region: us-east-1

\- Infrastructure management: Terraform

\- Implementation and validation date: December 7, 2026



\## Monitoring



\- Installed and configured Amazon CloudWatch Agent on the existing EC2 instance.

\- Enabled automatic agent startup.

\- Configured CPU, memory and disk monitoring.

\- Configured centralized Nginx access and error logs.

\- Configured centralized backend application output and error logs.

\- Configured cloud-init bootstrap logging.

\- Configured 14-day application log retention.

\- Created a centralized CloudWatch dashboard.

\- Configured CPU and memory utilization alarms with an 80% threshold.

\- Configured an Nginx HTTP 5xx error alarm.

\- Verified alarm and recovery email notifications using controlled alarm-state tests.



\## Security Auditing



\- Configured a multi-region AWS CloudTrail.

\- Configured private, encrypted S3 storage for audit logs.

\- Configured CloudTrail integration with CloudWatch Logs.

\- Configured 30-day CloudTrail CloudWatch log retention.

\- Configured 90-day CloudTrail S3 log retention.

\- Verified successful delivery of CloudTrail audit records.

\- Configured EventBridge rules for IAM and security group activity.

\- Configured cross-region forwarding of global security events.

\- Configured readable SNS messages using EventBridge input transformers.



\## Security Alert Validation



| Security event | Validation result |

|---|---|

| IAM CreateUser | Email received |

| IAM CreateAccessKey | Email received |

| IAM AttachUserPolicy | Email received |

| Security group ingress authorization | Email received |

| Security group ingress revocation | Email received |

| Root console login | Offline event pattern validation |

| AccessDenied threshold | Actual alarm and recovery verified |



The AccessDenied alarm was validated using 15 deliberately unauthorized requests from a temporary IAM identity. The configured threshold of 10 was exceeded, and SNS successfully delivered the alarm notification.



Temporary test IAM users, access keys, local AWS CLI profiles and security groups were removed after validation.



No actual root account login was required for the offline root login pattern test.



\## Cost Management



\- Configured a monthly AWS budget of USD 5.

\- Configured an actual-spend notification threshold of 80%.

\- Excluded credits from monitored budget calculations.

\- Verified successful budget threshold notification delivery.

\- Preserved the existing account budget.



The monitored monthly cost on December 7, 2026 was USD 7.368. Monitored cost does not necessarily represent the final payable bill after credits.



\## Infrastructure Validation



\- Phase 4 monitoring and security resources were deployed through Terraform.

\- Existing EC2, RDS, CloudFront and CI/CD infrastructure was preserved.

\- Terraform configuration validation succeeded.

\- The final development Terraform plan reported no infrastructure changes.

\- Backend and frontend pipelines remained successful.

\- No manual CI/CD pipeline executions were required.

\- The application and backend API remained healthy.



\## Design Decisions and Limitations



\- CloudTrail bucket force destruction remains disabled to protect audit records against accidental deletion.

\- The existing EC2 CloudWatch Agent was configured without replacing the instance.

\- CloudWatch Agent configuration is included in the Terraform bootstrap templates for future instances.

\- Fresh-instance bootstrap and reboot validation remain pending.

\- CPU, memory and HTTP 5xx notification delivery was validated through controlled alarm-state tests rather than deliberate application disruption.

\- PM2 wildcard log collection should be reviewed during future log rotation validation.

\- Production infrastructure validation remains outside the Phase 4 development deployment.



\## Phase 4 Evidence



Monitoring, security and budget validation screenshots are maintained in the screenshots directory.



The evidence includes CloudWatch dashboard configuration, alarm and recovery emails, SNS notification delivery, IAM security events, security group events and AWS Budget threshold notifications.



\## Phase 4 Conclusion



Monitoring, security auditing, alerting and cost management are implemented and validated in the development environment.



The existing Phase 3 CI/CD implementation remains operational. Production deployment and remaining project verification activities will be addressed in Phase 5 following a cost review.
