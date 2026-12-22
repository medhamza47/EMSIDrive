# Deployment

EMSIDrive runs in a Kubernetes cluster that Terraform creates on the computer, with
[kind](https://kind.sigs.k8s.io). It has two separate environments and shared monitoring.

| Namespace | Address | Content |
|---|---|---|
| `staging` | http://localhost:8180 | 1 API, 1 admin site, its own database |
| `production` | http://localhost:8280 | 2 API, 2 admin sites, its own database |
| `monitoring` | http://localhost:8380 (user `admin`) | Prometheus, Loki, Alloy, Grafana |

The admin site also forwards `/api/` to the API, so each environment has one address.
All ports are only open on the computer itself.

## Who does what

- `deploy/terraform`: the cluster, the namespaces, their limits and their generated secrets.
- `deploy/k8s/base`: the application. `overlays/staging` and `overlays/production` hold the differences.
- `deploy/k8s/monitoring`: monitoring, with the dashboard and alerts of `/monitoring`.
- `deploy/deploy.sh`: installs a version, waits for it, tests it, and goes back if it fails.

## First installation

You need Docker with about 4 GB of free memory, Terraform, kind, kubectl and Bash (Git Bash on Windows).

```bash
terraform -chdir=deploy/terraform init
terraform -chdir=deploy/terraform apply
```

The Terraform state contains the generated passwords. It stays on the computer and Git ignores it.

## Deploy a version

```bash
version=$(git rev-parse --short HEAD)
docker build -t emsidrive-api:$version -f backend/Dockerfile .
docker build -t emsidrive-admin:$version admin-web
deploy/deploy.sh staging $version
# check staging, then install the same images in production
deploy/deploy.sh production $version
deploy/deploy.sh monitoring
```

With images from the registry, sign in with `docker login ghcr.io` and add the prefix:

```bash
deploy/deploy.sh staging <commit SHA> ghcr.io/iir26-s1/devops-2026-g1-projet-group-4
```

If the new version does not start or fails the smoke test, the script puts the previous
one back and exits with an error. To go back by hand, deploy the previous version again.
Database migrations are not undone, so they must stay compatible with the previous version.

## Automatic deployment

`.github/workflows/cd.yml` starts when CI succeeds on `main` or `develop`:

1. It builds both images and publishes them to GitHub Container Registry, tagged with the commit.
2. It creates the infrastructure on the GitHub runner with Terraform, then runs `deploy.sh staging`
   with these images. The run fails if the application does not start or answer.

The team has no permanent server, so this staging disappears at the end of the run. Production
is a decision: someone runs `deploy/deploy.sh production <commit SHA> <prefix>` with the images
that passed staging.

## Look inside

```bash
export KUBECONFIG=$PWD/deploy/terraform/kubeconfig
kubectl get pods -A
kubectl -n production logs deployment/api
kubectl -n staging port-forward service/mailpit 8092:8025       # emails, http://localhost:8092
terraform -chdir=deploy/terraform output -raw grafana_password
```

Give an account the admin role:

```bash
kubectl -n staging exec postgres-0 -- psql -U emsidrive -c \
  "UPDATE users SET role = 'ADMIN' WHERE email = 'you@emsi-edu.ma'"
```

To send real emails, create a secret named `emsidrive-external` with `BREVO_API_KEY` and
`MAIL_FROM` in the namespace, then restart the API.

## Remove everything

`terraform -chdir=deploy/terraform destroy` deletes the cluster **and its databases**.
