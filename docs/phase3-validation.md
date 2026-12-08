# Phase 3 - Validation Evidence

## Pull requests

- PR 13: Phase 3 CI/CD and deployment stabilization.
- PR 14: CodeDeploy IAM permission correction.
- PR 15: Backend-only unit test improvements.
- PR 16: Frontend-only unit test improvements.
- PR 17: Refine homepage banner and remove temporary diagnostic text.

## Backend validation

- Pull request: 15.
- Automatic trigger: WebhookV2.
- Pipeline execution: 45082571-91fd-4986-bb3e-929656cd1c60.
- CodeDeploy deployment: d-H4XQO9I2M.
- Unit tests: 13 of 13 passed.
- Source, Build and Deploy stages succeeded.
- Frontend pipeline was not triggered.

## Frontend validation

- Pull request: 16.
- Automatic trigger: WebhookV2.
- Pipeline execution: 016fb4b6-97fd-4b01-9500-0e1dcb12fbb2.
- Unit tests: 13 of 13 passed.
- Production build succeeded.
- S3 deployment succeeded.
- CloudFront invalidation completed.
- Backend pipeline was not triggered.

## Visible frontend deployment validation

- Pull request: 17.
- Validation date: December 7, 2026.
- Target branch: develop.
- Merge revision: 2a97c357ca1b0dbe4e396d6a68d903bd8c3b3eca.
- Automatic trigger: WebhookV2.
- Pipeline execution: f6f0ce58-ee3c-4bb7-aa84-44cf9b9429e2.
- CodeBuild execution: 822ea15f-cba8-4c32-b558-ca71db123359.
- Local unit tests: 26 of 26 passed.
- Source and Build stages succeeded.
- CloudFront invalidation: I1Q5GIV20A2ESEZBRDP82XJFPS.
- CloudFront invalidation completed.
- Updated homepage subtitle verified.
- Temporary diagnostic banner removed.
- Frontend HTTP status: 200.
- Backend API remained healthy.
- Backend pipeline execution remained unchanged.
- Independent frontend deployment successfully demonstrated.

## Rollback validation

- Historical failed deployment: d-9EX2LS2ZL.
- Automatic rollback deployment: d-3AI87I2ZL.
- Previous successful application revision restored.

## Infrastructure validation

- Terraform formatting and validation passed.
- Development workspace plan reported no changes.
- Existing infrastructure preserved.

## Remaining project validation

- Production environment validation belongs to a later phase.
- Fresh infrastructure bootstrap and reboot validation remain pending.
- Monitoring, security auditing and cost management will be addressed in subsequent phases.

## Screenshots

![Backend pipeline](../screenshots/phase3-backend-pipeline-success.png)

![Frontend pipeline](../screenshots/phase3-frontend-pipeline-success.png)

![CloudFront application](../screenshots/phase3-cloudfront-application.png)
