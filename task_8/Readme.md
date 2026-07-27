# Loki and Promtail Setup

[Task Description](./Task.md)

## Install Loki

```bash
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update

helm upgrade --install loki grafana/loki \
	--namespace monitoring \
	--values values-loki.yaml
```

Deploy Promtail:

```bash
helm upgrade --install promtail grafana/promtail \
	--namespace monitoring \
	--set "config.clients[0].url=http://loki-gateway.monitoring.svc.cluster.local/loki/api/v1/push"
```

Validate:

```bash
k get pods -n monitoring
k get ds promtail -n monitoring
k logs -n monitoring ds/promtail --tail=50

k port-forward svc/loki-gateway 3100:80 -n monitoring
curl -s "http://localhost:3100/loki/api/v1/labels"
```

If labels are returned and Promtail logs show successful pushes, setup is working.

## 1. Create Azure Storage and Identity for Loki (Azure CLI)

This section is only required for AKS + Azure Blob Storage.

Important prerequisites on AKS:

- OIDC issuer must be enabled.
- Workload Identity must be enabled.

Set variables:

```bash
SUBSCRIPTION_ID="<SUBSCRIPTION_ID>"
RESOURCE_GROUP="<RESOURCE_GROUP_FOR_LOKI_STORAGE>"
LOCATION="<AZURE_REGION>"
STORAGE_ACCOUNT="<GLOBALLY_UNIQUE_STORAGE_ACCOUNT_NAME>"
AKS_RESOURCE_GROUP="<AKS_RESOURCE_GROUP>"
AKS_CLUSTER_NAME="<AKS_CLUSTER_NAME>"
IDENTITY_NAME="loki-workload-identity"
FEDERATED_CRED_NAME="loki-federated-credential"
K8S_NAMESPACE="monitoring"
K8S_SERVICE_ACCOUNT="loki"
```

Select subscription:

```bash
az account set --subscription "${SUBSCRIPTION_ID}"
```

Create resource group and storage account:

```bash
az group create -n "${RESOURCE_GROUP}" -l "${LOCATION}"

az storage account create \
	-n "${STORAGE_ACCOUNT}" \
	-g "${RESOURCE_GROUP}" \
	-l "${LOCATION}" \
	--sku Standard_LRS \
	--kind StorageV2
```

Create Loki blob containers:

```bash
az storage container create --account-name "${STORAGE_ACCOUNT}" --name loki-chunks --auth-mode login
az storage container create --account-name "${STORAGE_ACCOUNT}" --name loki-ruler --auth-mode login
```

Create user-assigned managed identity:

```bash
az identity create -g "${RESOURCE_GROUP}" -n "${IDENTITY_NAME}" -l "${LOCATION}"
```

Capture required IDs:

```bash
IDENTITY_CLIENT_ID=$(az identity show -g "${RESOURCE_GROUP}" -n "${IDENTITY_NAME}" --query clientId -o tsv)
IDENTITY_PRINCIPAL_ID=$(az identity show -g "${RESOURCE_GROUP}" -n "${IDENTITY_NAME}" --query principalId -o tsv)
STORAGE_ACCOUNT_ID=$(az storage account show -g "${RESOURCE_GROUP}" -n "${STORAGE_ACCOUNT}" --query id -o tsv)
AKS_OIDC_ISSUER_URL=$(az aks show -g "${AKS_RESOURCE_GROUP}" -n "${AKS_CLUSTER_NAME}" --query "oidcIssuerProfile.issuerUrl" -o tsv)
```

Create federated credential for Kubernetes service account:

```bash
az identity federated-credential create \
	--name "${FEDERATED_CRED_NAME}" \
	--identity-name "${IDENTITY_NAME}" \
	--resource-group "${RESOURCE_GROUP}" \
	--issuer "${AKS_OIDC_ISSUER_URL}" \
	--subject "system:serviceaccount:${K8S_NAMESPACE}:${K8S_SERVICE_ACCOUNT}" \
	--audiences api://AzureADTokenExchange
```

Grant blob access to the identity:

```bash
az role assignment create \
	--assignee-object-id "${IDENTITY_PRINCIPAL_ID}" \
	--assignee-principal-type ServicePrincipal \
	--role "Storage Blob Data Contributor" \
	--scope "${STORAGE_ACCOUNT_ID}"
```

Update `values-loki.yaml`:

- Set `loki.storage_config.azure.account_name` to `${STORAGE_ACCOUNT}`
- Set `loki.storage.azure.accountName` to `${STORAGE_ACCOUNT}`
- Set `loki.ruler.storage.azure.account_name` to `${STORAGE_ACCOUNT}`
- Set `serviceAccount.annotations.azure.workload.identity/client-id` to `${IDENTITY_CLIENT_ID}`

If you change Loki namespace or service account name in Helm values, set matching values in:

- `K8S_NAMESPACE`
- `K8S_SERVICE_ACCOUNT`

## 2. Add Helm Repositories

```bash
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update
```

## 3. Deploy Loki

Run Loki in distributed mode using the provided values file.

```bash
k create namespace monitoring --dry-run=client -o yaml | k apply -f -

helm upgrade --install loki grafana/loki \
	--namespace monitoring \
	--values values-loki.yaml
```

Check Loki resources:

```bash
k get pods -n monitoring -l app.kubernetes.io/name=loki
k get svc -n monitoring | grep loki
```

## 4. Deploy Promtail

Install Promtail as a DaemonSet so one agent runs on each node.

```bash
helm upgrade --install promtail grafana/promtail \
	--namespace monitoring \
	--set "config.clients[0].url=http://loki-gateway.monitoring.svc.cluster.local/loki/api/v1/push"
```

Check Promtail DaemonSet and pods:

```bash
k get ds promtail -n monitoring
k get pods -n monitoring -l app.kubernetes.io/name=promtail
```

## 5. Validate Node Log Collection

1. Confirm Promtail is reading host logs:

```bash
k logs -n monitoring ds/promtail --tail=50
```

2. Port-forward Loki gateway and query labels:

```bash
k port-forward svc/loki-gateway 3100:80 -n monitoring
curl -s "http://localhost:3100/loki/api/v1/labels"
```

3. Run a sample log query (example: all logs from namespace `kube-system` in last 5 minutes):

```bash
START=$(date -u -v-5M +%s%N)
END=$(date -u +%s%N)
curl -G "http://localhost:3100/loki/api/v1/query_range" \
	--data-urlencode 'query={namespace="kube-system"}' \
	--data-urlencode "start=${START}" \
	--data-urlencode "end=${END}" \
	--data-urlencode "limit=50"
```

If you receive streams with log entries, node-level collection works.

## Troubleshooting

- Promtail cannot send logs:
	- Verify Loki gateway service exists: `k get svc -n monitoring | grep loki-gateway`
	- Check Promtail config: `k get secret -n monitoring promtail -o yaml`

- Loki pods are not ready:
	- Inspect events: `k get events -n monitoring --sort-by=.metadata.creationTimestamp | tail -n 50`
	- Inspect pod logs: `k logs -n monitoring <loki-pod-name> --tail=100`

- No logs in query results:
	- Verify Promtail pods are running on nodes.
	- Check labels used in queries. Start with a broad query: `{job=~".+"}`
