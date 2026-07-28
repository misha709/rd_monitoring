variable "release_name" {
  type        = string
  description = "Helm release name"
  default     = "prometheus"
}

variable "namespace" {
  type        = string
  description = "Kubernetes namespace to install Prometheus into"
  default     = "monitoring"
}

variable "create_namespace" {
  type        = bool
  description = "Whether to create the namespace"
  default     = true
}

variable "namespace_labels" {
  type        = map(string)
  description = "Labels to apply to the namespace"
  default     = {}
}

variable "chart_name" {
  type        = string
  description = "Helm chart name"
  default     = "kube-prometheus-stack"
}

variable "chart_repository" {
  type        = string
  description = "Helm chart repository URL"
  default     = "https://prometheus-community.github.io/helm-charts"
}

variable "chart_version" {
  type        = string
  description = "Helm chart version (leave empty for latest)"
  default     = "77.12.0"
}

variable "prometheus_storage_size" {
  type        = string
  description = "PVC size for Prometheus (if using PVC)"
  default     = "10Gi"
}

variable "prometheus_retention" {
  type        = string
  description = "Prometheus retention time (ex. 15d)"
  default     = "15d"
}

variable "prometheus_scrape_interval" {
  type        = string
  description = "Global scrape interval"
  default     = "30s"
}

variable "prometheus_service_type" {
  type        = string
  description = "Kubernetes Service type for Prometheus server"
  default     = "ClusterIP"
}

variable "grafana_service_type" {
  type        = string
  description = "Kubernetes Service type for Grafana"
  default     = "ClusterIP"
}

variable "grafana_admin_password" {
  type        = string
  description = "Password for Grafana admin user (sensitive)"
  default     = "changeme"
  sensitive   = true
}

variable "alertmanager_enabled" {
  type        = bool
  description = "Enable Alertmanager"
  default     = true
}

variable "kube_state_metrics_enabled" {
  type        = bool
  description = "Enable kube-state-metrics"
  default     = true
}

variable "node_exporter_enabled" {
  type        = bool
  description = "Enable node-exporter"
  default     = true
}

variable "extra_values" {
  type        = any
  description = "Map with extra chart values to merge into values.yaml template"
  default     = {}
}

variable "helm_timeout_seconds" {
  type        = number
  description = "Timeout for Helm operations (seconds)"
  default     = 600
}
