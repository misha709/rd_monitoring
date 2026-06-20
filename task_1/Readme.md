# Introduction to Monitoring and Core Concepts

[Task Description](./Task.md)

This implementation uses an Ubuntu VM as the monitoring host, provisioned with Terraform from the shared folder.

## Answers:

- Provide a list of metrics that show CPU usage on your OS.
  - List:
    - `node_cpu_seconds_total{mode="user"}` - CPU time spent running user-space processes.
    - `node_cpu_seconds_total{mode="system"}` - CPU time spent in kernel-space.
    - `node_cpu_seconds_total{mode="idle"}` - CPU idle time.
    - `node_cpu_seconds_total{mode="iowait"}` - CPU time waiting for disk/network I/O.
    - `node_cpu_seconds_total{mode="steal"}` - CPU time stolen by hypervisor (virtualized environments).
    - `node_load1`, `node_load5`, `node_load15` - system load averages over 1, 5, and 15 minutes.
    - `node_procs_running` - number of processes currently runnable on CPU.
  
- Provide your [`prometheus.yml`](task_1/prometheus.yml) file.
- What metric collection interval is configured?
  - 15 sec 
- How many metric sources are configured?
  - 3 metric sources (3 scrape jobs):
    - prometheus: metrics from Prometheus itself (localhost:9090)
    - node: host-level system metrics from Node Exporter (localhost:9100)
    - mysqld: MySQL metrics from MySQL Exporter (localhost:9104)


## Repository Structure

- [task_1/prometheus.yml](task_1/prometheus.yml) contains the Prometheus scrape configuration.
- [task_1/services/prometheus.service](task_1/services/prometheus.service) contains the Prometheus systemd unit.
- [task_1/services/node_exporter.service](task_1/services/node_exporter.service) contains the Node Exporter systemd unit.
- [task_1/services/mysqld_exporter.service](task_1/services/mysqld_exporter.service) contains the MySQL Exporter systemd unit.

## VM Provisioning (Terraform)

See [task_1/Terraform.md](task_1/Terraform.md) for full VM provisioning instructions.

## Step 1 - Install Prometheus

Download the latest release from https://prometheus.io/download/.

```bash
wget https://github.com/prometheus/prometheus/releases/download/v3.12.0/prometheus-3.12.0.linux-amd64.tar.gz
tar -xvf prometheus-*.tar.gz
cd prometheus-*.linux-amd64
```

Install binaries and create required folders:

```bash
sudo cp prometheus /usr/local/bin/
sudo cp promtool /usr/local/bin/
sudo mkdir -p /etc/prometheus
sudo mkdir -p /var/lib/prometheus
```

Create user and set ownership:

```bash
sudo useradd --no-create-home --shell /usr/sbin/nologin prometheus
sudo chown prometheus:prometheus /usr/local/bin/prometheus
sudo chown prometheus:prometheus /usr/local/bin/promtool
sudo chown -R prometheus:prometheus /etc/prometheus
sudo chown -R prometheus:prometheus /var/lib/prometheus
```

Copy configuration from this repository:

```bash
sudo cp task_1/prometheus.yml /etc/prometheus/prometheus.yml
```

## Step 2 - Configure Prometheus systemd service

Copy the service unit from the repository:

```bash
sudo cp task_1/services/prometheus.service /etc/systemd/system/prometheus.service
sudo systemctl daemon-reload
sudo systemctl enable --now prometheus
sudo systemctl status prometheus
```

![Prometheus service](./images/systemd_prometheus.png)
![Prometheus UI](./images/prometheus_ui.png)

## Step 3 - Install and configure Node Exporter

Download and install Node Exporter:

```bash
wget https://github.com/prometheus/node_exporter/releases/download/v1.11.1/node_exporter-1.11.1.linux-amd64.tar.gz
tar -xvf node_exporter-*.tar.gz
cd node_exporter-*.linux-amd64
sudo cp node_exporter /usr/local/bin/
```

Create user and set permissions:

```bash
sudo useradd --no-create-home --shell /usr/sbin/nologin node_exporter
sudo chown node_exporter:node_exporter /usr/local/bin/node_exporter
```

Copy and start service:

```bash
sudo cp task_1/services/node_exporter.service /etc/systemd/system/node_exporter.service
sudo systemctl daemon-reload
sudo systemctl enable --now node_exporter
sudo systemctl status node_exporter
```

![Node exporter service](./images/node_exporter_service.png)
![Node exporter metrics](./images/node_exporter_ui.png)

## Step 4 - Install and configure MySQL Exporter

Create MySQL user for exporter access:

```sql
CREATE USER 'mysqld_exporter'@'localhost' IDENTIFIED BY 'STRONG_PASSWORD';
GRANT PROCESS, REPLICATION CLIENT, SELECT ON *.* TO 'mysqld_exporter'@'localhost';
FLUSH PRIVILEGES;
```

Create exporter credentials file:

```bash
sudo mkdir -p /etc/mysqld_exporter
sudo nano /etc/mysqld_exporter/my.cnf
```

Use this content in /etc/mysqld_exporter/my.cnf:

```ini
[client]
user=mysqld_exporter
password=STRONG_PASSWORD
```

Install MySQL exporter:

```bash
wget https://github.com/prometheus/mysqld_exporter/releases/download/v0.19.0/mysqld_exporter-0.19.0.linux-amd64.tar.gz
tar -xvf mysqld_exporter-*.tar.gz
cd mysqld_exporter-*.linux-amd64
sudo cp mysqld_exporter /usr/local/bin/
sudo useradd --no-create-home --shell /usr/sbin/nologin mysqld_exporter
sudo chown mysqld_exporter:mysqld_exporter /usr/local/bin/mysqld_exporter
sudo chown -R mysqld_exporter:mysqld_exporter /etc/mysqld_exporter
```

Copy and start service:

```bash
sudo cp task_1/services/mysqld_exporter.service /etc/systemd/system/mysqld_exporter.service
sudo systemctl daemon-reload
sudo systemctl enable --now mysqld_exporter
sudo systemctl status mysqld_exporter
```

![All targets](./images/targets.png)