# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 34 — Chapter 6: Alert Rules for the Wazuh Platform
# Section: 6.2 The Rule File
# Run on: pve
# Script 2 of chapter 6 in this part

pct exec 103 -- bash -lc '
FILE=/etc/prometheus/rules/wazuh-platform-alerts.yml

if [ -e "$FILE" ]; then
    echo "ERROR: File already exists; refusing to overwrite."
    stat "$FILE"
else
    cat > "$FILE" <<'"'"'YAML'"'"'
groups:
  - name: wazuh-platform
    interval: 15s
    rules:
      - alert: WazuhManagerDown
        expr: wazuh_manager_up{job="security-core"} == 0
        for: 1m
        labels:
          severity: critical
          component: wazuh-manager
        annotations:
          summary: "Wazuh Manager is not running"
          description: "Wazuh Manager has been unavailable for at least 1 minute."

      - alert: WazuhManagerDaemonDown
        expr: wazuh_manager_daemon_up{job="security-core"} == 0
        for: 1m
        labels:
          severity: critical
          component: wazuh-manager
        annotations:
          summary: "A required Wazuh Manager daemon is down"
          description: "A required Wazuh Manager daemon has been down for at least 1 minute. Check the daemon label."

      - alert: WazuhIndexerDown
        expr: wazuh_indexer_up{job="security-core"} == 0
        for: 1m
        labels:
          severity: critical
          component: wazuh-indexer
        annotations:
          summary: "Wazuh Indexer is unreachable"
          description: "Wazuh Indexer health endpoint has failed for at least 1 minute."

      - alert: WazuhDashboardDown
        expr: wazuh_dashboard_up{job="security-core"} == 0
        for: 1m
        labels:
          severity: warning
          component: wazuh-dashboard
        annotations:
          summary: "Wazuh Dashboard is unreachable"
          description: "Wazuh Dashboard endpoint has failed for at least 1 minute."

      - alert: WazuhAPIDown
        expr: wazuh_api_up{job="security-core"} == 0
        for: 1m
        labels:
          severity: critical
          component: wazuh-api
        annotations:
          summary: "Wazuh API is unreachable"
          description: "Wazuh API endpoint has failed for at least 1 minute."

      - alert: WazuhPlatformMetricsMissing
        expr: absent(wazuh_manager_up{job="security-core"}) or absent(wazuh_indexer_up{job="security-core"}) or absent(wazuh_dashboard_up{job="security-core"}) or absent(wazuh_api_up{job="security-core"})
        for: 1m
        labels:
          severity: critical
          component: wazuh-platform
        annotations:
          summary: "Wazuh Platform metrics are missing"
          description: "One or more Wazuh Platform health metrics have been absent from Prometheus for at least 1 minute."

      - alert: WazuhPlatformMetricsStale
        expr: time() - node_textfile_mtime_seconds{job="security-core",file="/var/lib/prometheus/node-exporter/wazuh_platform.prom"} > 60
        for: 0m
        labels:
          severity: critical
          component: wazuh-platform
        annotations:
          summary: "Wazuh Platform metrics file is stale"
          description: "The Wazuh Platform metrics textfile has not been updated for more than 60 seconds."
YAML
    echo "FILE_CREATED=$?"
    chmod 0644 "$FILE"
    echo "===== FILE DETAILS ====="
    stat -c "%A %U:%G %s bytes %n" "$FILE"
fi
'
