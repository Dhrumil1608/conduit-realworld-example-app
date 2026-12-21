# Phase 12 — VPC Endpoints

## 1. Overview

Validation date: 21 December 2026

Environment: dev

AWS Region: ap-south-1

Phase 12 implemented Terraform-managed VPC endpoints to

demonstrate private connectivity to AWS services while maintaining

application availability and controlling infrastructure costs.

## 2. Objectives

- Implement an Amazon S3 gateway endpoint.

- Implement a temporary AWS Secrets Manager interface endpoint.

- Restrict interface endpoint access using security groups.

- Validate private DNS resolution.

- Verify private API connectivity using CloudTrail.

- Remove billable endpoint resources after testing.

- Retain the S3 gateway endpoint.

- Confirm zero Terraform infrastructure drift.

## 3. Terraform module structure

The following files were introduced:

- terraform/modules/vpc_endpoints/main.tf

- terraform/modules/vpc_endpoints/variables.tf

- terraform/modules/vpc_endpoints/outputs.tf

- terraform/modules/vpc_endpoints/versions.tf

- terraform/vpc-endpoints.tf

The module is restricted to the development environment and

Terraform dev workspace.

The Secrets Manager interface endpoint is controlled by the

enable_secretsmanager_interface_endpoint variable, which defaults

to false.

## 4. Deployment results

Initial Terraform deployment:

| Action | Count |
|---|---:|
| Resources added | 3 |
| Resources changed | 0 |
| Resources destroyed | 0 |

Resources created:

| Resource | Type |
|---|---|
| Amazon S3 endpoint | Gateway |
| Secrets Manager endpoint | Interface |
| Endpoint security group | Security group |

## 5. Amazon S3 gateway endpoint

The S3 gateway endpoint was associated with both the public

and private route tables.

The AWS-managed S3 prefix list was successfully added to

both route tables.

The existing public internet gateway route remained intact.

The S3 gateway endpoint was retained because it has no

additional endpoint charge.

## 6. Secrets Manager interface endpoint

The temporary interface endpoint was deployed in a private

subnet with private DNS enabled.

Security group ingress was restricted to TCP port 443

from the application EC2 security group.

No unrestricted public ingress was configured.

Private DNS validation:

| Attribute | Result |
|---|---|
| EC2 private IP | 10.0.1.93 |
| Interface endpoint private IP | 10.0.11.163 |
| Private DNS resolution | Passed |
| Secrets Manager GetSecretValue | Passed |
| EC2 IAM role authentication | Passed |

The secret retrieval command displayed only the secret name.

No secret values were exposed during validation.

## 7. CloudTrail verification

CloudTrail independently confirmed the private Secrets Manager

API request.

| Attribute | Result |
|---|---|
| Date and time | 21 December 2026, 11:48:31 IST |
| API operation | GetSecretValue |
| Service | secretsmanager.amazonaws.com |
| Secret | conduit/dev/db |
| Source IP | 10.0.1.93 |
| VPC endpoint | vpce-036343be00ae3339b |
| Authentication | Application EC2 IAM role |
| API error | None |

The matching vpcEndpointId confirmed that the request

traversed the interface VPC endpoint.

## 8. Cost optimization and cleanup

After successful validation, the Secrets Manager interface

endpoint and its dedicated security group were removed

through Terraform.

Cleanup results:

| Action | Count |
|---|---:|
| Resources added | 0 |
| Resources changed | 0 |
| Resources destroyed | 2 |

The S3 gateway endpoint remained available.

The optional interface endpoint configuration was retained

in Terraform for future testing but disabled by default.

No additional NAT gateway was provisioned.

## 9. Post-cleanup connectivity

Following interface endpoint removal, the Secrets Manager

regional hostname returned public IP addresses.

The application EC2 instance successfully retrieved both

the database and application secrets using its IAM role.

The Docker backend remained healthy.

This confirmed that removing the temporary endpoint did not

break Secrets Manager access required by future deployments.

## 10. Final validation

| Validation | Result |
|---|---|
| Terraform formatting | Passed |
| Terraform validation | Passed |
| Terraform default configuration plan | No changes |
| Terraform detailed exit code | 0 |
| S3 gateway endpoint | Available |
| Secrets Manager interface endpoint | Removed |
| EC2 application | Healthy |
| Database connectivity | Operational |
| Docker container | Healthy |
| Failed system services | 0 |
| Frontend HTTP response | 200 |
| Backend API response | Successful |
| Weekend scheduling | Retained |

## 11. Evidence

- [CloudTrail verification](../screenshots/phase12-cloudtrail-validation.png)

- [Endpoint cleanup](../screenshots/phase12-endpoint-cleanup.png)

- [S3 gateway routing](../screenshots/phase12-s3-gateway-routing.png)

- [Post-cleanup connectivity](../screenshots/phase12-post-cleanup-connectivity.png)

- [Final Terraform validation](../screenshots/phase12-final-validation.png)

## 12. Conclusion

Phase 12 successfully demonstrated both gateway and interface

VPC endpoint architectures.

Private Secrets Manager access was validated through DNS

resolution, successful API execution and CloudTrail evidence.

The billable interface endpoint was removed after testing,

while the S3 gateway endpoint was retained.

The development environment remained operational, and

Terraform confirmed zero infrastructure drift.

## References

- https://docs.aws.amazon.com/vpc/latest/privatelink/vpc-endpoints-s3.html

- https://docs.aws.amazon.com/secretsmanager/latest/userguide/vpc-endpoint-overview.html

- https://docs.aws.amazon.com/awscloudtrail/latest/userguide/cloudtrail-event-reference-record-contents.html
