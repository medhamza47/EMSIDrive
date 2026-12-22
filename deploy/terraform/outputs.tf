output "cluster_name" {
  value = kind_cluster.main.name
}

output "kubeconfig" {
  description = "Path to give to kubectl --kubeconfig"
  value       = kind_cluster.main.kubeconfig_path
}

output "urls" {
  description = "Address of each environment"
  value       = { for name, env in var.environments : name => "http://localhost:${env.host_port}" }
}

output "grafana_url" {
  value = "http://localhost:${var.grafana_host_port}"
}

output "grafana_password" {
  value     = random_password.grafana.result
  sensitive = true
}
