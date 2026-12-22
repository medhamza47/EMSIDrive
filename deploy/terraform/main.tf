# Infrastructure only: the cluster, its environments, their limits and their secrets.
# The application itself is described in ../k8s and installed by ../deploy.sh.

resource "kind_cluster" "main" {
  name            = var.cluster_name
  node_image      = var.node_image
  kubeconfig_path = abspath("${path.module}/kubeconfig")
  wait_for_ready  = true

  kind_config {
    kind        = "Cluster"
    api_version = "kind.x-k8s.io/v1alpha4"

    node {
      role = "control-plane"

      dynamic "extra_port_mappings" {
        for_each = var.environments
        content {
          container_port = extra_port_mappings.value.node_port
          host_port      = extra_port_mappings.value.host_port
          listen_address = "127.0.0.1"
        }
      }

      extra_port_mappings {
        container_port = 30300
        host_port      = var.grafana_host_port
        listen_address = "127.0.0.1"
      }
    }
  }
}

resource "kubernetes_namespace_v1" "environment" {
  for_each = var.environments

  metadata {
    name = each.key
    labels = {
      "app.kubernetes.io/part-of" = "emsidrive"
      # Refuses containers that run as root or ask for extra privileges.
      "pod-security.kubernetes.io/enforce" = "restricted"
    }
  }
}

resource "kubernetes_resource_quota_v1" "environment" {
  for_each = var.environments

  metadata {
    name      = "limits"
    namespace = kubernetes_namespace_v1.environment[each.key].metadata[0].name
  }
  spec {
    hard = {
      "limits.memory" = each.value.memory
      "pods"          = each.value.pods
    }
  }
}

resource "random_password" "database" {
  for_each = var.environments
  length   = 32
  special  = false
}

resource "random_password" "jwt" {
  for_each = var.environments
  length   = 64
  special  = false
}

# Each environment has its own secrets: a staging token is worthless in production.
resource "kubernetes_secret_v1" "app" {
  for_each = var.environments

  metadata {
    name      = "emsidrive-secrets"
    namespace = kubernetes_namespace_v1.environment[each.key].metadata[0].name
  }
  data = {
    DB_PASSWORD = random_password.database[each.key].result
    JWT_SECRET  = random_password.jwt[each.key].result
  }
}

resource "kubernetes_namespace_v1" "monitoring" {
  metadata {
    name   = "monitoring"
    labels = { "app.kubernetes.io/part-of" = "emsidrive" }
  }
}

resource "random_password" "grafana" {
  length  = 24
  special = false
}

resource "kubernetes_secret_v1" "grafana" {
  metadata {
    name      = "grafana"
    namespace = kubernetes_namespace_v1.monitoring.metadata[0].name
  }
  data = {
    GF_SECURITY_ADMIN_PASSWORD = random_password.grafana.result
  }
}
