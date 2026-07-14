# Monitoring Cluster Setup

`k` is used as an alias for `kubectl` in all examples below.

## 1. Create or Delete the Kind Cluster

Create:

```bash
kind create cluster -n monitoring
```

Delete:

```bash
kind delete cluster -n monitoring
```

## 2. Install kube-prometheus-stack

```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo add kube-state-metrics https://kubernetes.github.io/kube-state-metrics
helm repo update

k create namespace monitoring
helm install kube-prometheus-stack prometheus-community/kube-prometheus-stack \
	--namespace monitoring \
	--values values.yaml
```

![Installed Prometheus](images/prometheus_setup_screenshot.png)

## 3. Open Prometheus UI

Forward port:

```bash
k port-forward svc/kube-prometheus-stack-prometheus 9090:9090 -n monitoring
```

Then open: http://localhost:9090/

![Prometheus Overview](images/prometheus_overview.png)

## 4. Deploy the Weather Service

Go to `shared/WeatherService`.

Build and push image:

```bash
docker build -t misha709/weather-service:latest .
docker push misha709/weather-service:latest
```

Deploy Kubernetes manifests:

```bash
cd k8s
k apply -f deployment.yaml,service.yaml,podmonitor.yaml
```

Forward service port:

```bash
k port-forward svc/weather-service 8080:8080
```

![Weather Service Endpoint](images/weather_api_overview.png)

## 5. Verify Custom Metric

The Weather controller exposes a custom counter that tracks endpoint calls:

`weatherservice_weather_endpoint_calls`

![Weather Counter](images/weather_counter.png)