terraform {
  required_providers {
    helm = {
      source  = "hashicorp/helm"
      version = ">= 2.0.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.0.0"
    }
  }
}

locals {
  values_yaml = templatefile("${path.module}/values.yaml.tpl", {
    prometheus_storage_size    = var.prometheus_storage_size
    prometheus_retention       = var.prometheus_retention
    grafana_admin_password     = var.grafana_admin_password
    alertmanager_enabled       = var.alertmanager_enabled
    kube_state_metrics_enabled = var.kube_state_metrics_enabled
    node_exporter_enabled      = var.node_exporter_enabled
    prometheus_service_type    = var.prometheus_service_type
    grafana_service_type       = var.grafana_service_type
    prometheus_scrape_interval = var.prometheus_scrape_interval
  })
}

resource "kubernetes_namespace" "prometheus" {
  count = var.create_namespace ? 1 : 0
  metadata {
    name = var.namespace
    labels = var.namespace_labels
  }
}

resource "helm_release" "prometheus" {
  name       = var.release_name
  repository = var.chart_repository
  chart      = var.chart_name
  version    = var.chart_version
  namespace  = var.namespace

  # Rendered values file from template
  values = [
    local.values_yaml,
    yamlencode(var.extra_values)
  ]

  timeout = var.helm_timeout_seconds
  atomic  = true
  create_namespace = false  # we manage namespace explicitly (optional)
}
