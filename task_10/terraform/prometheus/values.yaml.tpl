## kube-prometheus-stack values template
## Template variables passed by Terraform:
## prometheus_storage_size, prometheus_retention, grafana_admin_password,
## alertmanager_enabled, kube_state_metrics_enabled, node_exporter_enabled,
## prometheus_service_type, grafana_service_type, prometheus_scrape_interval

# Prometheus server configuration
prometheus:
  prometheusSpec:
    retention: "${prometheus_retention}"
    storageSpec:
      volumeClaimTemplate:
        spec:
          accessModes: ["ReadWriteOnce"]
          resources:
            requests:
              storage: "${prometheus_storage_size}"
    service:
      type: ${prometheus_service_type}

# global scrape interval
global:
  scrape_interval: "${prometheus_scrape_interval}"

# Enable/disable components
kubeStateMetrics:
  enabled: ${kube_state_metrics_enabled}

nodeExporter:
  enabled: ${node_exporter_enabled}

alertmanager:
  enabled: ${alertmanager_enabled}

# Grafana
grafana:
  adminPassword: "${grafana_admin_password}"
  service:
    type: ${grafana_service_type}

# Extra chart values are merged as a separate values document in helm_release.
