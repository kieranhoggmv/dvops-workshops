#!/usr/bin/env bash
# Run with 'bash ./vm-setup.sh'

# Install dependencies and prometheus
sudo apt update
sudo apt install ca-certificates curl jq prometheus prometheus-node-exporter -y

# Bind the node exporter to 127.0.0.1:9100
cat << 'EOF' | sudo tee /etc/default/prometheus-node-exporter > /dev/null
# /etc/default/prometheus-node-exporter
# Configuration for prometheus-node-exporter service
ARGS="--web.listen-address=127.0.0.1:9100"
EOF

# Restart the node exporter to ensure options are applied
sudo systemctl restart prometheus-node-exporter
sudo systemctl enable prometheus-node-exporter

# Inject deliberate target misconfiguration into Prometheus configuration
cat << 'EOF' | sudo tee /etc/prometheus/prometheus.yml > /dev/null
# /etc/prometheus/prometheus.yml
# Global configuration for Prometheus server

global:
  scrape_interval: 15s
  evaluation_interval: 15s
  scrape_timeout: 10s

# Alertmanager configuration
alerting:
  alertmanagers:
    - static_configs:
        - targets: []

# Rule files listing
rule_files:

# Telemetry scrape configurations
scrape_configs:
  - job_name: "prometheus"
    static_configs:
      - targets: ["localhost:9090"]

  - job_name: "node_exporter"
    scrape_interval: 5s
    static_configs:
      - targets: ["10.0.0.5:9100"]
        labels:
          environment: "production"
          tier: "infrastructure"
EOF

# Set correct ownership and restart Prometheus service
sudo chown -R prometheus:prometheus /etc/prometheus
sudo systemctl restart prometheus
sudo systemctl enable prometheus
