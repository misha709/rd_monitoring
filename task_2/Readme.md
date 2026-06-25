# PromQL Fundamentals and Metrics Collection Configuration

[Task Description](./Task.md)

This implementation builds upon the monitoring infrastructure from Task 1, adding advanced PromQL queries and container monitoring with cAdvisor.

## Answers:

- PromQL Queries (with aggregation, time-based aggregation, and histogram_quantile)
  - Query 1 (Aggregation):
    - Description: Average CPU load by cores - aggregates CPU time across cores
    - Query: `avg(rate(node_cpu_seconds_total{mode!="idle"}[5m])) by (cpu)`
    - ![Query 1](./images/q1.png)
  
  - Query 2 (Time-based Aggregation):
    - Description: Average available memory over 10 minutes - tracks memory trends
    - Query: `avg_over_time(node_memory_MemAvailable_bytes[10m]) / 1024 / 1024`
    - ![Query 2](./images/q2.png)
  
  - Query 3 (Histogram Quantile):
    - Description: 95th percentile of Prometheus HTTP request duration
    - Query: `histogram_quantile(0.95, rate(prometheus_http_request_duration_seconds_bucket[5m]))`
    - ![Query 3](./images/q3.png)
  
  - Query 4 (Aggregation with Time-based):
    - Description: Sum of network traffic received aggregated by device over 5 minutes
    - Query: `sum(rate(node_network_receive_bytes_total[5m])) by (device)`
    - ![Query 4](./images/q4.png)
  
  - Query 5 (Histogram Quantile for HTTP Requests):
    - Description: 99th percentile of Prometheus HTTP request latency in seconds
    - Query: `histogram_quantile(0.99, sum(rate(prometheus_http_request_duration_seconds_bucket[5m])) by (le))`
    - ![Query 5](./images/q5.png)

## Repository Structure

- [prometheus.yml](./prometheus.yml) contains the updated Prometheus scrape configuration with cAdvisor.

## Step 1 - Install and Configure cAdvisor

Install Docker and run containers to have what to monitor.

Go to cAdvisor page and get latest version of script
```
VERSION=0.55.1 # use the latest release version from https://github.com/google/cadvisor/releases
sudo docker run \
  --volume=/:/rootfs:ro \
  --volume=/var/run:/var/run:ro \
  --volume=/sys:/sys:ro \
  --volume=/var/lib/docker/:/var/lib/docker:ro \
  --volume=/dev/disk/:/dev/disk:ro \
  --publish=8080:8080 \
  --detach=true \
  --name=cadvisor \
  --privileged \
  --device=/dev/kmsg \
  ghcr.io/google/cadvisor:$VERSION # for versions prior to v0.53.0, use gcr.io/cadvisor/cadvisor instead
```

## Step 2 - Add cAdvisor to Prometheus Configuration
sudo nano /etc/prometheus/prometheus.yml
```
  - job_name: "cadvisor"
    static_configs:
    - targets: ["localhost:8080"]
```

## Step 3 - Verify cAdvisor Metrics

![cAdvisor metrics](./images/cadvisor_metrics.png)