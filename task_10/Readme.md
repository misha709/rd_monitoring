# Prometheus and Grafana via Terraform

[Task Description](./Task.md)

This task automates deployment of Prometheus and Grafana to Kubernetes using Terraform and Helm.

## Repository Structure

- [terraform/main.tf](./terraform/main.tf) configures providers and calls the Prometheus module.
- [terraform/prometheus/main.tf](./terraform/prometheus/main.tf) creates namespace and deploys kube-prometheus-stack via helm_release.
- [terraform/prometheus/variables.tf](./terraform/prometheus/variables.tf) contains module input variables.
- [terraform/prometheus/values.yaml.tpl](./terraform/prometheus/values.yaml.tpl) is a values template for kube-prometheus-stack.
- [terraform/prometheus/outputs.tf](./terraform/prometheus/outputs.tf) exposes deployment outputs.

## Prerequisites

- Kubernetes cluster is available and current kube-context points to that cluster.
- Terraform is installed.
- Helm is installed.

## 1. Review Terraform Configuration

Root module uses:

- Kubernetes provider with kubeconfig from local machine.
- Helm provider.
- Module source at [terraform/prometheus](./terraform/prometheus).

Default module settings in [terraform/main.tf](./terraform/main.tf):

- release_name: monitoring
- namespace: monitoring
- create_namespace: true
- prometheus_storage_size: 50Gi
- prometheus_retention: 30d
- prometheus_scrape_interval: 15s

## 2. Initialize Terraform

Run from task folder:

```bash
cd task_10/terraform
terraform init
```

This downloads providers and initializes module dependencies.

## 3. Plan Changes

```bash
terraform plan
```

Expected resources include:

- kubernetes_namespace for monitoring (if enabled).
- helm_release for kube-prometheus-stack.

## 4. Apply Configuration

```bash
terraform apply
```

Approve the plan when prompted.

## 5. Verify Deployment

Check resources in Kubernetes:

```bash
k get ns monitoring
k get pods -n monitoring
k get svc -n monitoring
```

Port-forward Prometheus:

```bash
k port-forward svc/monitoring-kube-prometheus-prometheus -n monitoring 9090:9090
```

Open http://localhost:9090

Port-forward Grafana:

```bash
k port-forward svc/monitoring-grafana -n monitoring 3000:80
```

Open http://localhost:3000 and log in with user admin.

Grafana password comes from variable grafana_admin_password in [terraform/main.tf](./terraform/main.tf).

## 6. Customization Examples

You can change module variables in [terraform/main.tf](./terraform/main.tf), for example:

- namespace
- chart_version
- prometheus_storage_size
- prometheus_retention
- service types for Prometheus and Grafana

For advanced chart customization, pass extra Helm values through extra_values variable in [terraform/main.tf](./terraform/main.tf).

## 7. Destroy Resources

To remove installed resources:

```bash
cd task_10/terraform
terraform destroy
```

## Notes

- The current setup stores a Grafana admin password in Terraform code for learning purposes.
- For production usage, move sensitive values to secure secret management.
