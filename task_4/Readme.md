# Grafana

`k` is used as an alias for `kubectl` in all examples below.

## 1. Create or Delete the Kind Cluster

Create:

```bash
kind create cluster -n monitoring-grafana
```

Delete:

```bash
kind delete cluster -n monitoring-grafana
```


Create values file to create kube-prometheus-stack, most of the values are set by default to see what can override call:
```bash
helm show values oci://ghcr.io/prometheus-community/charts/kube-prometheus-stack > values.yaml
```

after pulling confirm that section contains grafana enabled in values.yaml
```yaml
grafana:
  enabled: true
  namespaceOverride: ""
```

create namespace:
```
k create namespace monitoring
```

Then install helm chart:
```
helm install kube-prometheus-stack oci://ghcr.io/prometheus-community/charts/kube-prometheus-stack --namespace monitoring --values values.yaml
```

After installing need get credentiasl:
```
k --namespace monitoring get secrets kube-prometheus-stack-grafana -o jsonpath="{.data.admin-password}" | base64 -d ; echo
```
`PDtwkJXftRUBA9Uxv1q6lHM14Wx1zjPyrAN9j3ym`

And to access grafana from local need to expose port:
```
export POD_NAME=$(k --namespace monitoring get pod -l "app.kubernetes.io/name=grafana,app.kubernetes.io/instance=kube-prometheus-stack" -oname)
k --namespace monitoring port-forward $POD_NAME 3000
```

## 2. Custom Dashboard

Dashboard JSON file:

- [dashboard.json](dashboard.json)

Dashboard preview:

![Custom Grafana dashboard](images/dashboard.png)


