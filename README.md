# EMSIDrive

EMSIDrive is a shared student project for group `p51_5`.

This repository contains the imported EMSIDrive development history and the
team's classroom submission history. The original commits and authors are
preserved.

## Team

- Hamza — project setup and documentation
- Ali — application functionality
- Youssef — tests and validation
- Nabil — CI/CD and deployment

## Repository structure

- `mobile/` — Flutter mobile application
- `backend/` — Spring Boot API and database migrations
- `admin-web/` — Angular administration interface
- `docs/` — contribution and project documentation

## Run everything with Docker

You only need Docker. From the repository root:

```bash
cp .env.example .env      # then change the two secrets
docker compose up --build --wait
```

| Service | Address |
|---|---|
| Admin site | http://localhost:8091 |
| API and Swagger UI | http://localhost:8090/swagger-ui/index.html |
| Mail inbox (Mailpit) | http://localhost:8092 |

The API creates the database tables at startup. Emails, such as registration
codes, stay in Mailpit and never leave your computer. Change the ports in `.env`
if one is already in use.

To open the admin site, register an account, then give it the admin role:

```bash
docker compose exec postgres psql -U emsidrive -c \
  "UPDATE users SET role = 'ADMIN' WHERE email = 'you@emsi-edu.ma'"
```

`docker compose down` stops the stack and keeps the data. Adding `-v` also
deletes the data.

## Monitoring and logs

Add `GRAFANA_PASSWORD` to `.env`, then start the stack with its monitoring:

```bash
docker compose -f compose.yaml -f compose.monitoring.yaml up --build --wait
```

| Service | Address | Role |
|---|---|---|
| Grafana | http://localhost:8094 (user `admin`) | EMSIDrive dashboard: usage, speed, errors, logs |
| Prometheus | http://localhost:8093 | Collects metrics every 15 seconds, evaluates the alerts |

Loki stores the logs of all containers for 7 days and Alloy sends them there. The
API serves its metrics on a private port that is not published. Alert rules are in
[`monitoring/prometheus/alerts.yml`](./monitoring/prometheus/alerts.yml); they are
shown in Prometheus, no message is sent yet.

## Deploy to Kubernetes

Terraform creates a local cluster with a staging and a production environment, and
`deploy/deploy.sh` installs a version there. See [`docs/DEPLOYMENT.md`](./docs/DEPLOYMENT.md).

## Quality and pipelines

- **CI** (`.github/workflows/ci.yml`): on every push and pull request, builds and tests the API,
  the admin site and the mobile application, then runs SonarQube. Reports are attached to the run.
- **CD** (`.github/workflows/cd.yml`): after a successful CI on `main` or `develop`, publishes the images and
  installs them in a staging environment.
- `scripts/quality.sh` runs the same SonarQube analysis on your computer.

Planning is in [`docs/BACKLOG.md`](./docs/BACKLOG.md), design in [`docs/conception`](./docs/conception)
and [`EMSIDrive_maquettes_mobile.html`](./EMSIDrive_maquettes_mobile.html).

## Contribution workflow

Create a focused branch from `main`, make a meaningful commit, and push it for
review. Use your own GitHub account so GitHub attributes your commits correctly.

```bash
git switch main
git pull --ff-only origin main
git switch -c feature/short-description
git add <files>
git commit -m "Describe the change"
git push -u origin feature/short-description
```

See [`docs/CONTRIBUTING.md`](./docs/CONTRIBUTING.md) for the shared rules.

