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

This fork extends the RealWorld application with Terraform-managed AWS infrastructure, Docker containerization and secure GitHub Actions CI/CD.

**Live development application:** [Conduit RealWorld](https://d33aduqc9lwofj.cloudfront.net/)

### Current AWS Architecture

- Terraform infrastructure organized into twelve reusable modules.
- Independent backend and frontend GitHub Actions workflows.
- GitHub OIDC authentication without long-lived AWS access keys in GitHub Actions.
- Docker containerization and Amazon ECR image registry.
- Amazon EC2, Nginx and RDS PostgreSQL.
- Amazon S3 and CloudFront frontend hosting.
- AWS Systems Manager deployment automation.
- Parameter Store and Secrets Manager integration.
- CloudWatch monitoring, security notifications and AWS Budgets.
- Automated container rollback and reboot recovery.

Development is active. Production infrastructure is not currently provisioned, and production deployment remains disabled.

### Documentation

- [Deployment guide](docs/DEPLOYMENT.md)
- [Phase 3 CI/CD](docs/phase3-cicd.md)
- [Phase 3 validation evidence](docs/phase3-validation.md)
- [Terraform infrastructure](terraform/README.md)
- [Phase 4 - Monitoring, Security and Cost Management](docs/phase4-monitoring-security.md)
- [Phase 5 - Multi-Environment Infrastructure](docs/phase5-validation.md)
- [Phase 7 - Parameter Store](docs/phase7-parameter-store.md)
- [Phase 8 - Docker and ECR](docs/phase8-docker-ecr.md)
- [Phase 9 - GitHub Actions](docs/phase9-github-actions.md)
- [Phase 10 - Terraform Modularization](docs/phase10-terraform-modularization.md)

### Phase 3 results

- Backend and frontend pipelines automatically triggered and independently validated.
- 26 unit tests passed.
- CodeDeploy automatic rollback demonstrated.
- Development Terraform plan reports no changes.
- Successful pipeline and application screenshots retained.

## Phase 4 — Monitoring, Security and Cost Management

The development environment includes:

- CloudWatch Agent, centralized logs and dashboards.
- CPU, memory and Nginx error alarms.
- SNS email notifications.
- CloudTrail security auditing.
- EventBridge security event notifications.
- AccessDenied threshold monitoring.
- AWS Budget cost monitoring.

See [Phase 4 implementation and validation](docs/phase4-monitoring-security.md).

### Phase 5 - Multi-Environment Infrastructure

Completed on December 9, 2026.

- Independent development and production Terraform workspaces.
- Environment-specific infrastructure and safety guards.
- Automated production frontend and backend CI/CD.
- Database isolation and application functionality validation.
- Automated EC2 bootstrap and reboot recovery.
- Independent monitoring and alerting.
- Successful Terraform zero-drift validation.
- Temporary production infrastructure destroyed after validation.
- Development environment preserved.

[Phase 5 Implementation and Validation](docs/phase5-validation.md)
