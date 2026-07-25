# Task 5: Alertmanager + Custom Alerts

Cluster bootstrap (Prometheus + Grafana) is described in [Setup.md](./Setup.md).

## Goal

Implement and verify:

- CPU alert: usage > 80% for 2 minutes
- USE alert: disk saturation
- RED alert: HTTP 5xx rate

## What is already configured

In [values.yaml](./values.yaml):

- `alertmanager.enabled: true`
- `additionalPrometheusRulesMap.custom-weather-alerts`
- 3 required alerts:
  - `NodeCpuUsageHigh`
  - `NodeDiskSaturationHigh`
  - `WeatherServiceHttp5xxRate`
- noisy default alert is disabled:
  - `defaultRules.disabled.NodeClockNotSynchronising: true`

## Apply changes

```bash
helm upgrade kube-prometheus-stack oci://ghcr.io/prometheus-community/charts/kube-prometheus-stack \
  --namespace monitoring \
  --values values.yaml
```

## Verify Prometheus rules

```bash
k -n monitoring get prometheusrules
k -n monitoring describe prometheusrule kube-prometheus-stack-custom-weather-alerts
```

## Configure Slack notifications

Alert rules remain in PrometheusRule (`additionalPrometheusRulesMap`).
Slack routing is configured in `alertmanager.config` and Slack webhook is injected via Kubernetes Secret.

### 1) Create Slack webhook secret

```bash
k -n monitoring delete secret alertmanager-slack --ignore-not-found
k -n monitoring create secret generic alertmanager-slack \
  --from-literal=webhook-url='https://hooks.slack.com/services/T000/B000/XXXX'
```

### 2) Ensure Alertmanager uses the secret

Verify these blocks exist in [values.yaml](./values.yaml):

- `alertmanager.alertmanagerSpec.secrets` contains `alertmanager-slack`
- `alertmanager.config.receivers[].slack_configs[].api_url_file` points to:
  `/etc/alertmanager/secrets/alertmanager-slack/webhook-url`

### 3) Re-apply Helm values

```bash
helm upgrade kube-prometheus-stack oci://ghcr.io/prometheus-community/charts/kube-prometheus-stack \
  --namespace monitoring \
  --values values.yaml
```

### 4) Verify Alertmanager objects

```bash
k -n monitoring get secret alertmanager-slack
k -n monitoring get pods -l app.kubernetes.io/name=alertmanager
k -n monitoring logs statefulset/kube-prometheus-stack-alertmanager --tail=100
```

## Trigger required alerts

Replace `<weather-service-host>` with your service endpoint or local port-forward target.

### CPU > 80% for 2 minutes

```bash
curl "http://<weather-service-host>/weather/cpu-load?durationSeconds=180"
```

### USE: disk saturation

`NodeDiskSaturationHigh` is active by rule. In a small lab cluster it may fire naturally when disk usage is high.

### RED: HTTP 5xx rate

```bash
for i in {1..10}; do
  curl -s -o /dev/null -w "%{http_code}\n" "http://<weather-service-host>/weather?throwError=true"
done
```

## Check active alerts (correct way)

There is no standard Kubernetes `alerts` resource for `kubectl get alerts`.
Use Alertmanager API/UI instead.

1. Port-forward Alertmanager:

```bash
k -n monitoring port-forward svc/kube-prometheus-stack-alertmanager 9093:9093
```

2. In another terminal, check active alerts via API:

```bash
curl -s http://127.0.0.1:9093/api/v2/alerts
```

3. Or open UI:

- http://127.0.0.1:9093/#/alerts

Expected alert names:

- `NodeCpuUsageHigh`
- `NodeDiskSaturationHigh`
- `WeatherServiceHttp5xxRate`

## Results

### Firing alert in Alertmanager

![Firing alert in Alertmanager](./images/firing_alert.png)

### Slack notification received

![Slack notification received](./images/received_alert_slack.png)

