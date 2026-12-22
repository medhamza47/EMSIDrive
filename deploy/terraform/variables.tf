variable "cluster_name" {
  description = "Name of the local Kubernetes cluster"
  type        = string
  default     = "emsidrive"
}

variable "node_image" {
  description = "Kubernetes version, as published for kind 0.33"
  type        = string
  default     = "kindest/node:v1.36.4@sha256:099e049362a1526b2db71494e1947aae99bd16290d7c895f2b7ea312e3cbfaed"
}

variable "environments" {
  description = "Namespaces that receive the application, with their published port and limits"
  type = map(object({
    host_port = number
    node_port = number
    memory    = string
    pods      = number
  }))
  default = {
    staging    = { host_port = 8180, node_port = 30080, memory = "3Gi", pods = 10 }
    production = { host_port = 8280, node_port = 30090, memory = "4Gi", pods = 20 }
  }
}

variable "grafana_host_port" {
  description = "Port of the cluster's Grafana on this computer"
  type        = number
  default     = 8380
}
