output "release_name" {
  value       = helm_release.prometheus.name
  description = "Helm release name"
}

output "namespace" {
  value       = var.namespace
  description = "Namespace where Prometheus is installed"
}

output "chart" {
  value       = "${var.chart_repository}/${var.chart_name}"
  description = "Chart reference used"
}
