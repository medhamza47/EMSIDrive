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

