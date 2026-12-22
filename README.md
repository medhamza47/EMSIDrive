# DevOps Team Project

Shared DevOps project for group `p51_5`.

## Team

- Hamza — project setup and documentation
- Ali — core application functionality
- Youssef — tests and validation
- Nabil — CI/CD and deployment configuration

## Repository structure

```text
.
├── docs/       Project and contribution documentation
├── src/        Application source code
├── tests/      Automated tests
└── README.md   Project overview and setup instructions
```

## Getting started

1. Clone the repository:

   ```bash
   git clone https://github.com/iir26-S1/devops-2026-g1-projet-group-4.git
   cd devops-2026-g1-projet-group-4
   ```

2. Add the project dependencies and implementation under `src/`.
3. Add automated tests under `tests/`.
4. Run the project and tests using the commands documented here once the application stack has been selected.

## Contribution workflow

Create a focused branch for each change, make a meaningful commit, and push it to the shared repository. Keep commits small enough to review and do not rewrite another member's commits.

```bash
git switch -c feature/short-description
git add <files>
git commit -m "Describe the change"
git push -u origin feature/short-description
```

Before submitting, make sure the final branch contains the work of all four members and that the project documentation matches the implementation.

