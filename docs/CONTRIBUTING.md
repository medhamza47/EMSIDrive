# Contributing

## Shared rules

- Use your own GitHub account when committing so contributions are attributed correctly.
- Write one commit for one logical change.
- Use imperative commit messages, such as `Add health check endpoint`.
- Pull the latest `main` before starting new work.
- Do not force-push to `main`.

## Team responsibilities

- Hamza maintains the project structure and general documentation.
- Ali implements the core application feature.
- Youssef writes tests and reports or fixes defects.
- Nabil maintains automation, CI, and deployment configuration.

## Suggested workflow

```bash
git switch main
git pull --ff-only origin main
git switch -c feature/your-change
# edit files, then verify the change
git add .
git commit -m "Describe the change"
git push -u origin feature/your-change
```

