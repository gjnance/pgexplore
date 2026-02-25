# Postgres Explorer

A web-based PostgreSQL database browser with relational display and CRUD operations.

## Tech Stack

- **Python 3.11** + FastAPI + SQLAlchemy (async)
- **HTMX** + Tailwind CSS (no full-page reloads)
- **PostgreSQL 15**
- **Azure Container Apps** + Azure PostgreSQL Flexible Server
- **Docker Compose** for local development

## Local Development

### Prerequisites

- Docker and Docker Compose
- Python 3.11+ and [Poetry](https://python.poetry.org/docs/#installation) (for running tests locally)

### Setup

1. Copy the example environment file:
   ```bash
   cp .env.example .env
   ```

2. Start the app and database:
   ```bash
   docker compose up -d --build
   ```

   This starts:
   - `db` — PostgreSQL 15, port 5432, initialised from `migrations/init.sql`
   - `app` — FastAPI app with hot-reload, port 8000

3. Open [http://localhost:8000](http://localhost:8000)

4. View logs:
   ```bash
   docker compose logs -f app
   ```

5. Stop:
   ```bash
   docker compose down
   ```

   To also remove the database volume:
   ```bash
   docker compose down -v
   ```

### Troubleshooting: Port Already in Use

If `docker compose up` fails with `port is already allocated` on 5432 or 8000, a previous pgexplore instance may still be running. Stop it first:

```bash
docker compose down
docker compose up -d --build
```

### Environment Variables

| Variable | Default | Description |
|---|---|---|
| `DATABASE_URL` | `postgresql+asyncpg://pgexplore:pgexplore@localhost:5432/pgexplore` | Async SQLAlchemy connection string |
| `SECRET_KEY` | `change-me-in-production` | Session signing key |
| `DEBUG` | `true` | Enable debug mode |
| `APP_TITLE` | `Postgres Explorer` | Browser title |
| `AZURE_CLIENT_ID` | *(empty)* | Azure AD app client ID (optional) |
| `AZURE_CLIENT_SECRET` | *(empty)* | Azure AD client secret (optional) |
| `AZURE_TENANT_ID` | *(empty)* | Azure AD tenant ID (optional) |
| `AZURE_REDIRECT_URI` | `http://localhost:8000/auth/callback` | OAuth2 redirect URI (optional) |

## Database Schemas

| Schema | Purpose |
|---|---|
| `pgexplore` | App metadata — relational rules (`rules`), user preferences (`user_preferences`) |
| `sample_data` | Demo data — `contacts`, `countries`, `regions`, `localities` |

Both schemas are created by `migrations/init.sql`, which runs automatically when the Docker Compose `db` container is first created.

## Running Tests

### Unit Tests

Install dependencies:
```bash
poetry install
```

Start a local database (Docker Compose handles this, or set `DATABASE_URL` to an existing PostgreSQL instance):
```bash
docker compose up -d db
```

Run:
```bash
poetry run pytest tests/ --ignore=tests/functional/ -v
```

### Functional Tests (Playwright)

Functional tests require a running app instance and `APP_URL` or `--base-url`:

```bash
poetry run playwright install --with-deps chromium
poetry run pytest tests/functional/ --base-url=http://localhost:8000 -v
```

### Pre-commit Hooks

```bash
poetry run pre-commit install
```

Hooks run `ruff` lint and format checks on every commit.

## CI/CD

### Workflows

| Workflow | Trigger | Description |
|---|---|---|
| `ci.yml` | Push/PR to `main`, `pre-release` | Lint, type-check, unit tests, Docker build |
| `deploy-pre-release.yml` | Push to `pre-release` branch | Full deploy pipeline: CI → build → provision → DB reset → deploy → functional tests |
| `deploy-prod.yml` | Manual (`workflow_dispatch`) | Gated production deploy — requires passing CI and pre-release for the specified commit SHA |
| `teardown-pre-release.yml` | Manual (`workflow_dispatch`) | Destroys all pre-release Azure resources via `terraform destroy` |

### Environments

| Environment | PostgreSQL | Networking | Terraform Workspace |
|---|---|---|---|
| `pre-release` | Public (firewall: allow all) | No VNet | `pgexplore-pre-release` |
| `prod` | Private subnet | VNet + private DNS | `pgexplore-prod` |

### Required GitHub Secrets

| Secret | Description |
|---|---|
| `ACR_LOGIN_SERVER` | Azure Container Registry login server URL |
| `ACR_USERNAME` | ACR admin username |
| `ACR_PASSWORD` | ACR admin password |
| `AZURE_CREDENTIALS` | Azure service principal JSON (for `az login`) |
| `TF_API_TOKEN` | Terraform Cloud API token |
| `PRE_RELEASE_POSTGRES_PASSWORD` | Admin password for pre-release PostgreSQL |
| `PRE_RELEASE_APP_SECRET_KEY` | Session key for pre-release app |
| `PRE_RELEASE_RESOURCE_GROUP` | Resource group name for pre-release env |
| `PRE_RELEASE_CONTAINER_APP_NAME` | Container App name for pre-release env |
| `RESOURCE_GROUP` | Resource group name for prod env |
| `CONTAINER_APP_NAME` | Container App name for prod env |

### Branch Protection

Configure in GitHub → Settings → Branches for `pre-release` and `prod`:
- Require pull request before merging
- Require status checks: `Lint & Type Check`, `Test`, `Build Docker Image`
- Require branches to be up to date
- Do not allow bypassing

### Deploying to Production

1. Merge your changes to `pre-release` and verify `deploy-pre-release.yml` passes (all 6 jobs).
2. Note the commit SHA from that merge.
3. Go to **Actions → Deploy to Production → Run workflow** and enter the commit SHA.
4. The workflow verifies:
   - All 3 CI checks passed for that SHA
   - At least one successful `deploy-pre-release.yml` run for that SHA
5. On success, the image is built and pushed as `prod-<sha>`, then the production Container App is updated.

## Infrastructure

Terraform configuration lives in `terraform/`. Key variables:

| Variable | Default | Description |
|---|---|---|
| `environment` | `dev` | Resource name suffix (`pre-release` or `prod`) |
| `location` | `East US` | Azure region |
| `enable_private_networking` | `true` | VNet + private DNS for PostgreSQL (set `false` for pre-release) |
| `postgres_admin_username` | `pgexplore_admin` | PostgreSQL admin login |
| `postgres_admin_password` | *(required)* | PostgreSQL admin password (sensitive) |
| `app_secret_key` | `change-me-in-production` | Session signing key (sensitive) |

Terraform Cloud organisation: `Nance`, workspace tag: `pgexplore`.
