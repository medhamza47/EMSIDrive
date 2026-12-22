#!/usr/bin/env bash
# Installs one version of EMSIDrive in one environment, and undoes it if it does not start.
#   deploy/deploy.sh staging|production <version> [image prefix]
#   deploy/deploy.sh monitoring
# With no image prefix, the images come from this computer. Otherwise they are pulled,
# for example from ghcr.io/iir26-s1/devops-2026-g1-projet-group-4
set -euo pipefail
cd "$(dirname "$0")"

target=${1:?usage: deploy.sh staging|production|monitoring [version] [image prefix]}
export KUBECONFIG="$PWD/terraform/kubeconfig"
cluster=${CLUSTER_NAME:-emsidrive}
[ -f "$KUBECONFIG" ] || { echo "No cluster yet: run terraform -chdir=deploy/terraform apply first" >&2; exit 1; }

if [ "$target" = monitoring ]; then
  kubectl kustomize --load-restrictor LoadRestrictionsNone k8s/monitoring | kubectl apply -f -
  for name in prometheus loki alloy grafana; do
    kubectl -n monitoring rollout status "deployment/$name" --timeout=240s
  done
  exit 0
fi

case $target in staging) port=8180 ;; production) port=8280 ;; *) echo "Unknown environment: $target" >&2; exit 1 ;; esac
version=${2:?missing version}
prefix=${3:-}
api=${prefix:+$prefix/}emsidrive-api:$version
admin=${prefix:+$prefix/}emsidrive-admin:$version

# The cluster has no access to this computer's images nor to the registry's login.
for image in "$api" "$admin"; do
  [ -z "$prefix" ] || docker pull -q "$image"
  kind load docker-image "$image" --name "$cluster"
done

# Fill in the version without changing the versioned files.
kubectl kustomize "k8s/overlays/$target" \
  | sed -e "s|image: emsidrive-api\$|image: $api|" -e "s|image: emsidrive-admin\$|image: $admin|" \
  | kubectl apply -f -

undo() {
  echo "Version $version did not start in $target: going back to the previous one" >&2
  kubectl -n "$target" get pods >&2
  for name in api admin; do kubectl -n "$target" rollout undo "deployment/$name" >&2 || true; done
  exit 1
}
kubectl -n "$target" rollout status statefulset/postgres --timeout=180s
for name in api admin; do
  kubectl -n "$target" rollout status "deployment/$name" --timeout="${TIMEOUT:-240s}" || undo
done

./smoke-test.sh "http://localhost:$port" || undo
echo "$target runs version $version: http://localhost:$port"
