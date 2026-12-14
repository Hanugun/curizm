# Curizm

[![Checks](https://github.com/Hanugun/curizm/actions/workflows/checks.yml/badge.svg)](https://github.com/Hanugun/curizm/actions/workflows/checks.yml)

Curizm is a small, runnable backend prototype: a NestJS REST API with interactive OpenAPI documentation and a separate Terraform configuration for PostgreSQL on Amazon RDS. The API serves a seeded user from memory, so you can explore it and run every API check without a database, AWS account, or credentials.

## Try the API

Use Node.js 22 and the pnpm version pinned in [`package.json`](package.json). With Corepack installed:

```sh
corepack pnpm install --frozen-lockfile
corepack pnpm run start:dev
```

Open [Swagger UI](http://localhost:3000/api-docs) to try the endpoints, or run:

```sh
curl --fail --silent --show-error http://localhost:3000/users/1
# {"id":1,"name":"John Doe"}
```

| Endpoint | Returns |
| --- | --- |
| `GET /example` | A sample JSON response to try the API. |
| `GET /users` | The in-memory user list. |
| `GET /users/1` | The seeded user, John Doe. |
| `GET /api-docs` | Interactive Swagger UI. |
| `GET /api-docs-json` | The generated OpenAPI document. |

The API is read-only and has no authentication or persistence. To run the compiled server, use `corepack pnpm run build` followed by `corepack pnpm run start:prod`.

## Architecture and deployment

```mermaid
flowchart LR
    subgraph API["Local API · NestJS + TypeScript"]
        Client["HTTP client"] --> Controllers["App and Users controllers"]
        Controllers --> Users["UsersService · in-memory fixture"]
        Bootstrap["NestJS bootstrap"] --> Swagger["Swagger UI and OpenAPI JSON"]
    end
    subgraph AWS["Separate AWS infrastructure · Terraform"]
        Root["terraform/main.tf"] --> SG["Security group · TCP 5432 allowlist"]
        Root --> RDS["Private PostgreSQL · Amazon RDS"]
        SG --> RDS
        RDS --> Secret["RDS-managed master secret · AWS Secrets Manager"]
    end
```

[`src/main.ts`](src/main.ts) starts the NestJS app on port 3000 and mounts Swagger. [`src/users/`](src/users/) owns the users module, controller, and in-memory service. Unit tests sit next to the source, and [`test/`](test/) contains the Jest/Supertest HTTP tests.

[`terraform/main.tf`](terraform/main.tf) defines a private PostgreSQL 16.1 RDS instance and its security group in AWS Seoul (`ap-northeast-2`). It does not declare a VPC or DB subnet group, so it relies on AWS defaults. Clients need private network access and an allowed IPv4 CIDR. The `rds_endpoint` output is the database endpoint, not an API URL. RDS manages the master password in Secrets Manager.

Terraform does **not** deploy the NestJS app, and the app does **not** connect to RDS. This is a prototype infrastructure configuration: no remote state backend is configured, deletion protection is disabled, and the final snapshot is skipped. Before planning a deployment, verify that the configured engine version and instance class are available and configure a protected state backend. If these resources already exist, recover the original state from a secure copy or import the resources before applying. Do not run a fresh apply against an existing deployment without its state.

### Environment and credentials

| Setting | When it applies | Purpose |
| --- | --- | --- |
| None | API setup, runtime, and tests | Port 3000 is set in code. The API does not load a `.env` file. |
| `TF_VAR_database_client_cidrs` | Terraform plan/apply | Required set of trusted IPv4 CIDRs, e.g. `'["10.0.1.0/24"]'`. Replace the example with your private client network. |
| `AWS_PROFILE` | Terraform plan/apply, if using a named AWS profile | Optional selector for AWS credentials. The provider can also use its standard credential chain, such as an IAM role. Not needed for validation. |

## Checks

[GitHub Actions](.github/workflows/checks.yml) runs these checks for pull requests and pushes to `main`. Run them from the repository root after installing dependencies:

```sh
corepack pnpm run lint
corepack pnpm run typecheck
corepack pnpm test --runInBand
corepack pnpm run test:e2e --runInBand
corepack pnpm run build
```

To check the infrastructure locally with Terraform 1.14.3, run:

```sh
terraform -chdir=terraform fmt -check -recursive
terraform -chdir=terraform init -backend=false -input=false -lockfile=readonly
terraform -chdir=terraform validate
```

Initialization downloads the provider recorded in the lockfile. These checks do not contact your AWS account, create resources, or deploy the API.
