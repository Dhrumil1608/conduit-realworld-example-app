# ![RealWorld Example App](logo.png)

> **React / Vite + SWC / Express.js / Sequelize / PostgreSQL codebase containing real world examples (CRUD, auth, advanced patterns, etc) that adheres to the [RealWorld](https://realworld.io/) spec and API.**

This codebase was created to demonstrate a fully fledged fullstack application built with **React / Vite + SWC / Express.js / Sequelize / PostgreSQL** including CRUD operations, authentication, routing, pagination, and more.

**[Upstream demo app](https://conduit-realworld-example-app.fly.dev/)&nbsp;&nbsp;|&nbsp;&nbsp;[With Create React App](https://github.com/TonyMckes/conduit-realworld-example-app/tree/create-react-app)&nbsp;&nbsp;|&nbsp;&nbsp;[Other RealWorld Example Apps](https://codebase.show/projects/realworld?category=fullstack)**

> For more information on how to this works with other frontends/backends, head over to the [RealWorld](https://github.com/gothinkster/realworld) repo.

---

## Getting Started

These instructions will help you install and run the project on your local machine for development and testing.

### Prerequisites

Before you run the project, make sure that you have the following tools and software installed on your computer:

- Text editor/IDE (e.g., VS Code, Sublime Text, Atom)
- [Git](https://git-scm.com/downloads)
- [Node.js](https://nodejs.org/en/download/) `v18.11.0+`
- [NPM](https://www.npmjs.com/) (usually included with Node.js)
- SQL database

### Installation

To install the project on your computer, follow these steps:

1. Clone the repository to your local machine.

   ```bash
   git clone https://github.com/Dhrumil1608/conduit-realworld-example-app.git
   ```

2. Navigate to the project directory.

   ```bash
   cd conduit-realworld-example-app
   ```

3. Install project dependencies by running the command:

   ```bash
   npm install
   ```

### Configuration

1. Create a `.env` file in the root directory of the project
2. Add the required environment variables as specified in the [`.env.example`](backend/.env.example) file
3. (Optional) update the Sequelize configuration parameters in the [`config.js`](backend/config/config.js) file
4. If you are **not** using PostgreSQL, you may also have to install the driver for your database:

   <details>
   <summary>Use one of the following commands to install:</summary><br/>

   > Note: `-w backend` option is used to install it in the backend [`package.json`](backend/package.json).

   ```bash
   npm install -w backend pg pg-hstore  # Postgres (already installed)
   npm install -w backend mysql2
   npm install -w backend mariadb
   npm install -w backend sqlite3
   npm install -w backend tedious       # Microsoft SQL Server
   npm install -w backend oracledb      # Oracle Database
   ```

   > :information_source: Visit [Sequelize - Installing](https://sequelize.org/docs/v6/getting-started/#installing) for more infomation.

   ***

   </details>

5. Create database specified by configuration by executing

   > :warning: Please, make sure you have already created a superuser for your database.

   ```bash
   npm run sqlz -- db:create
   ```

   > :information_source: The command `npm run sqlz` is an alias for `npx -w backend sequelize-cli`.  
   > Execute `npm run sqlz -- --help` to see more of `sequelize-cli` commands availables.

6. Optionally you can run the following command to populate your database with some dummy data:

   ```bash
   npm run sqlz -- db:seed:all
   ```

### Usage

#### Development Server

To run the project, follow these steps:

1. Start the development server by executing the command:

   ```bash
   npm run dev
   ```

2. Open a web browser and navigate to:
   - Home page should be available at [`http://localhost:3000/`](http://localhost:3000).
   - API endpoints should be available at [`http://localhost:3001/api`](http://localhost:3001/api).

#### Running Tests

To run tests, simply run the following command:

```bash
npm run test
```

#### Production

The following command will build the production version of the app:

```bash
npm run start
```

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.

## Acknowledgments

- [RealWorld](https://realworld.io/)
- [RealWorld (GitHub)](https://github.com/gothinkster/realworld)
- [CodebaseShow](https://codebase.show/)
- [How to write a Good readme](https://bulldogjob.com/news/449-how-to-write-a-good-readme-for-your-github-project)

## AWS DevOps Capstone - Dhrumil Shah

This project extends the RealWorld application with Terraform-managed AWS infrastructure, secure CI/CD, containerized deployments, monitoring, security controls and cost optimization.

### Application Availability

- Development: https://d33aduqc9lwofj.cloudfront.net/
- Development API: https://d33aduqc9lwofj.cloudfront.net/api/tags
- AWS Region: ap-south-1
- Production: https://d28v3vauwvv7np.cloudfront.net/
- Production API: https://d28v3vauwvv7np.cloudfront.net/api/tags

The development backend and database are automatically stopped during weekends to reduce AWS compute costs.

### Current AWS Architecture

- Infrastructure as Code using six core Terraform modules (`vpc`, `ec2`, `rds`, `s3-cloudfront`, `monitoring`, `cicd`) plus the shared `account-baseline` module.
- Amazon VPC with public and private subnets across two Availability Zones.
- Amazon EC2 running Docker and Nginx.
- Amazon RDS PostgreSQL in private subnets.
- Amazon S3 and CloudFront for frontend hosting.
- Amazon ECR for container image storage.
- GitHub Actions for independent frontend and backend CI/CD.
- GitHub OIDC for temporary AWS authentication.
- AWS Systems Manager for remote access and deployment automation.
- AWS Secrets Manager for application credentials.
- AWS Systems Manager Parameter Store for application configuration.
- Amazon CloudWatch for monitoring, logging and alarms.
- AWS CloudTrail and EventBridge for security auditing.
- AWS Budgets and standardized resource tagging.
- EventBridge Scheduler for automated weekend cost optimization.
- Amazon S3 Gateway VPC Endpoint.
- Optional Secrets Manager Interface VPC Endpoint.
- Amazon S3 remote Terraform state with DynamoDB state locking.

### Implementation and Validation

| Phase | Implementation | Status |
|---|---|---|
| 1 | AWS networking and foundational infrastructure | Completed |
| 2 | Application infrastructure and deployment | Completed |
| 3 | Automated CI/CD and rollback validation | Completed - historical architecture |
| 4 | Monitoring, security and budget management | Completed |
| 5 | Multi-environment infrastructure | Completed - development and production deployed and validated |
| 6 | Custom domain and certificate configuration | Deferred |
| 7 | Systems Manager Parameter Store | Completed |
| 8 | Docker and Amazon ECR | Completed |
| 9 | GitHub Actions and disabled legacy CI/CD | Completed |
| 10 | Terraform modularization | Completed |
| 11 | AWS cost optimization and resource tagging | Completed |
| 11 Addendum | Automated weekend scheduling | Completed |
| 12 | VPC endpoints and private connectivity | Completed |

### Environment Separation

| Configuration | Development | Production |
|---|---|---|
| GitHub branch | develop | main |
| GitHub environment | dev | prod |
| Terraform workspace | dev | prod |
| Infrastructure status | Provisioned | Provisioned |
| Automatic deployment | Enabled | Enabled |

Production was reprovisioned and validated on 22 December 2026 using Terraform. Both environments passed zero-drift validation and frontend/backend health checks. Production CI/CD, reboot recovery and database persistence were successfully validated.

Production deployment remains protected by repository-level and environment-level release gates, which were enabled for the validated release.

### Cost Optimization

- Standardized Project, Environment, Owner and ManagedBy resource tags.
- Activated AWS cost allocation tags.
- AWS Budget monitoring and email notifications.
- AWS Cost Explorer analysis.
- EC2 and RDS rightsizing assessments.
- Reserved Instance pricing comparisons without purchasing commitments.
- Storage and image lifecycle management.
- Automated weekend shutdown and startup.

| Scheduled Action | Time (IST) |
|---|---|
| Stop development EC2 and RDS | Friday, 18:30 |
| Start development EC2 and RDS | Monday, 10:00 |

Estimated weekend scheduling savings:

- USD 10.59 per month.
- USD 127.08 per year.
- Approximately 37.8% reduction in scheduled compute running hours.

These estimates exclude storage, backups, public IPv4 charges and other continuing AWS charges.

### Documentation

- [AWS Deployment Guide](docs/DEPLOYMENT.md)
- [Terraform Infrastructure](terraform/README.md)
- [Phase 3 - CI/CD](docs/phase3-cicd.md)
- [Phase 3 - Validation](docs/phase3-validation.md)
- [Phase 4 - Monitoring and Security](docs/phase4-monitoring-security.md)
- [Phase 5 - Multi-Environment Infrastructure](docs/phase5-validation.md)
- [Phase 7 - Parameter Store](docs/phase7-parameter-store.md)
- [Phase 8 - Docker and ECR](docs/phase8-docker-ecr.md)
- [Phase 9 - GitHub Actions](docs/phase9-github-actions.md)
- [Phase 10 - Terraform Modularization](docs/phase10-terraform-modularization.md)
- [Phase 11 - AWS Cost Report](docs/COST-REPORT.md)
- [Phase 12 - VPC Endpoints](docs/phase12-vpc-endpoints.md)
- [Implementation Screenshots](screenshots/)
- [AWS Architecture Diagrams](docs/ARCHITECTURE.md)
- [Final Capstone Validation](docs/FINAL-VALIDATION.md)

### Security and Operational Validation

- GitHub OIDC authentication.
- IAM role-based AWS access.
- Private PostgreSQL database.
- Secrets Manager credential storage.
- ECR image vulnerability scanning.
- Non-root backend container execution.
- Automated container rollback.
- EC2 reboot and weekend recovery validation.
- CloudTrail private endpoint verification.
- Terraform zero-drift validation.
- Git history secret scanning using Gitleaks.

### Known Limitations

- Each environment uses a single EC2 backend instance.
- Development backend availability is intentionally suspended during scheduled weekends.
- Phase 6 custom domain configuration and origin-side HTTPS are intentionally deferred.
- Container rollback does not automatically reverse database migrations.
- The Secrets Manager interface endpoint was validated and removed to avoid recurring charges. The S3 gateway endpoint remains active.
