# Phase 3 - AWS CI/CD

## Overview

This project implements independent backend and frontend CI/CD pipelines using AWS CodePipeline, CodeBuild, CodeDeploy and CodeConnections.

## Backend pipeline

- Source: GitHub develop branch.
- Build: Node.js 22, npm ci, Vitest backend tests and JavaScript syntax validation.
- Deployment: AWS CodeDeploy to Ubuntu EC2.
- Process management: PM2 running under the ubuntu user.
- Reverse proxy: Nginx.
- Automatic rollback enabled for deployment failures.

## Frontend pipeline

- Source: GitHub develop branch.
- Build: Node.js 22, frontend Vitest tests and Vite production build.
- Deployment: Private S3 bucket.
- Content delivery: Amazon CloudFront.
- CloudFront invalidation runs after successful deployment.

## Automatic triggering

- Backend changes trigger the backend pipeline.
- Frontend changes trigger the frontend pipeline.
- Shared dependency and test configuration changes trigger both pipelines.
- Documentation-only changes are expected not to trigger either pipeline.

## Validation

- Backend unit tests: 13 passed.
- Frontend unit tests: 13 passed.
- Independent automatic triggering verified.
- Automatic rollback demonstrated.
- Terraform development plan: no changes.
