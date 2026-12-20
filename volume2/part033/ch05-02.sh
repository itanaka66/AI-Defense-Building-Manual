# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 33 — Chapter 5: Alert Rules
# Section: 5.2 The Rule File
# Run on: pve
# Script 2 of chapter 5 in this part

pct exec 103 -- bash -lc '
install -d -o root -g root -m 0755 /etc/prometheus/rules

cat > /etc/prometheus/rules/wazuh-collector-alerts.yml <<'"'"'EOF'"'"'
groups:
  - name: wazuh-collector
    interval: 15s
    rules:
      - alert: WazuhCollectorDown
        expr: wazuh_collector_service_up{job="security-core"} == 0
        for: 1m
        labels:
          severity: critical
          component: wazuh-collector
        annotations:
          summary: "Wazuh Collector is not running"
          description: "The Wazuh Collector service has been down for at least 1 minute."

      - alert: WazuhCollectorStateInvalid
        expr: wazuh_collector_state_valid{job="security-core"} == 0
        for: 1m
        labels:
          severity: critical
          component: wazuh-collector
        annotations:
          summary: "Wazuh Collector state is invalid"
          description: "The Collector state file or its position validation has failed."

      - alert: WazuhCollectorInodeMismatch
        expr: wazuh_collector_inode_match{job="security-core"} == 0
        for: 1m
        labels:
          severity: warning
          component: wazuh-collector
        annotations:
          summary: "Wazuh alert file inode mismatch"
          description: "The Collector state inode does not match the current alerts.json inode."

      - alert: WazuhCollectorBacklog
        expr: wazuh_collector_unread_bytes{job="security-core"} > 1048576
        for: 2m
        labels:
          severity: warning
          component: wazuh-collector
        annotations:
          summary: "Wazuh Collector backlog is growing"
          description: "Unread alert data exceeds 1 MiB for at least 2 minutes."

      - alert: WazuhCollectorRestarted
        expr: increase(wazuh_collector_restarts_total{job="security-core"}[5m]) > 0
        for: 0m
        labels:
          severity: warning
          component: wazuh-collector
        annotations:
          summary: "Wazuh Collector restarted"
          description: "The systemd restart counter increased during the last 5 minutes."

      - alert: WazuhCollectorMetricsStale
        expr: time() - node_textfile_mtime_seconds{job="security-core",file="/var/lib/prometheus/node-exporter/wazuh_collector.prom"} > 60
        for: 0m
        labels:
          severity: critical
          component: wazuh-collector
        annotations:
          summary: "Wazuh Collector metrics file is stale"
          description: "The Collector metrics textfile has not been updated for more than 60 seconds."

      - alert: WazuhCollectorMetricsMissing
        expr: absent(wazuh_collector_service_up{job="security-core"})
        for: 1m
        labels:
          severity: critical
          component: wazuh-collector
        annotations:
          summary: "Wazuh Collector metrics are missing"
          description: "Prometheus has not received the Collector service metric for at least 1 minute."

      - alert: SecurityCoreNodeExporterDown
        expr: up{job="security-core"} == 0
        for: 1m
        labels:
          severity: critical
          component: node-exporter
        annotations:
          summary: "Security-core Node Exporter is unreachable"
          description: "Prometheus cannot scrape security-core Node Exporter."

      - alert: SecurityCoreTargetMissing
        expr: absent(up{job="security-core"})
        for: 1m
        labels:
          severity: critical
          component: node-exporter
        annotations:
          summary: "Security-core scrape target is missing"
          description: "The security-core scrape target is absent from Prometheus."
EOF

echo "===== FILE PERMISSIONS ====="
stat -c "%A %U:%G %n" /etc/prometheus/rules/wazuh-collector-alerts.yml
echo "===== RULE FILE ====="
cat /etc/prometheus/rules/wazuh-collector-alerts.yml
'
