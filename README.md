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

