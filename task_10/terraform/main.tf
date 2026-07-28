provider "kubernetes" {
  config_path = "~/.kube/config"
#  config_context = "your-context" # optional
}

provider "helm" {
#   kubernetes {
#     config_path = "~/.kube/config"
#   }
}

module "prometheus" {
  source = "./prometheus"

  release_name              = "monitoring"
  namespace                 = "monitoring"
  create_namespace          = true
  prometheus_storage_size   = "50Gi"
  prometheus_retention      = "30d"
  grafana_admin_password    = "S3cureP@ss!"
  prometheus_scrape_interval = "15s"
}
