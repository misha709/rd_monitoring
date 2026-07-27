# Tempo and Alloy Setup

[Task Description](./Task.md)

`k` is used as an alias for `kubectl` in all examples below.

## Repository Structure

- [tempo-values.yaml](./tempo-values.yaml) contains Helm values for Tempo.
- [alloy-values-trace-only.yaml](./alloy-values-trace-only.yaml) contains Alloy config for OTLP trace ingest and forwarding to Tempo.
- [send_trace.sh](./send_trace.sh) sends a sample OTLP trace payload.
- [tempo-test.yaml](./tempo-test.yaml) deploys a test workload that can generate traces in-cluster.

## 1. Add Helm Repository

```bash
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update
```

## 2. Deploy Tempo

```bash
k create namespace tempo --dry-run=client -o yaml | k apply -f -

helm upgrade --install tempo grafana/tempo-distributed \
	--namespace tempo \
	--values tempo-values.yaml
```

Verify Tempo resources:

```bash
k get pods -n tempo
k get svc -n tempo
```

## 3. Deploy Alloy

```bash
k create namespace alloy --dry-run=client -o yaml | k apply -f -

helm upgrade --install alloy grafana/alloy \
	--namespace alloy \
	--values alloy-values-trace-only.yaml
```

Verify Alloy resources:

```bash
k get pods -n alloy
k get svc -n alloy
```

## 4. Send a Trace to Tempo

Forward Alloy OTLP/HTTP to localhost:

```bash
k port-forward -n alloy svc/alloy 54141:4318
```

In another terminal, send a sample trace:

```bash
chmod +x send_trace.sh
./send_trace.sh
```

Validate that Tempo receives spans:

```bash
k logs -n tempo deploy/tempo-distributor --tail=100
```

Because `tempo-values.yaml` enables `log_received_spans`, distributor logs should show accepted spans.

## 5. Optional: Generate Continuous Test Traces

```bash
k apply -f tempo-test.yaml
k get pods -n tempo -l app=xk6-tracing
```

This test deployment continuously generates traces to `tempo-distributor:4317`.

## Troubleshooting

- `k port-forward -n alloy svc/alloy 54141:4318` fails:
	- Check service name in namespace: `k get svc -n alloy`.
- No spans in Tempo logs:
	- Confirm Alloy is running: `k get pods -n alloy`.
	- Check Alloy logs: `k logs -n alloy deploy/alloy --tail=100`.
	- Confirm Tempo distributor endpoint in [alloy-values-trace-only.yaml](./alloy-values-trace-only.yaml) is `tempo-distributor.tempo.svc.cluster.local:4317`.