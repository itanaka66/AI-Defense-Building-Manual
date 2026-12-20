# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 35 — Chapter 1: Preparing the Rule Tests
# Section: 1.2 The Test File
# Run on: pve
# Script 2 of chapter 1 in this part

pct exec 103 -- bash -lc '
cat > /tmp/wazuh-platform-alerts.test.yml <<'"'"'YAML'"'"'
rule_files:
  - /etc/prometheus/rules/wazuh-platform-alerts.yml

evaluation_interval: 15s

tests:
  - name: normal-no-alerts
    interval: 15s
    input_series:
      - series: wazuh_manager_up{job="security-core"}
        values: "1+0x8"
      - series: wazuh_manager_daemon_up{job="security-core",daemon="wazuh-analysisd"}
        values: "1+0x8"
      - series: wazuh_indexer_up{job="security-core"}
        values: "1+0x8"
      - series: wazuh_dashboard_up{job="security-core"}
        values: "1+0x8"
      - series: wazuh_api_up{job="security-core"}
        values: "1+0x8"
      - series: node_textfile_mtime_seconds{job="security-core",file="/var/lib/prometheus/node-exporter/wazuh_platform.prom"}
        values: "120+0x8"
    alert_rule_test:
      - eval_time: 2m
        alertname: WazuhManagerDown
        exp_alerts: []
      - eval_time: 2m
        alertname: WazuhManagerDaemonDown
        exp_alerts: []
      - eval_time: 2m
        alertname: WazuhIndexerDown
        exp_alerts: []
      - eval_time: 2m
        alertname: WazuhDashboardDown
        exp_alerts: []
      - eval_time: 2m
        alertname: WazuhAPIDown
        exp_alerts: []
      - eval_time: 2m
        alertname: WazuhPlatformMetricsMissing
        exp_alerts: []
      - eval_time: 2m
        alertname: WazuhPlatformMetricsStale
        exp_alerts: []

  - name: service-down-alerts
    interval: 15s
    input_series:
      - series: wazuh_manager_up{job="security-core"}
        values: "0+0x8"
      - series: wazuh_manager_daemon_up{job="security-core",daemon="wazuh-analysisd"}
        values: "0+0x8"
      - series: wazuh_indexer_up{job="security-core"}
        values: "0+0x8"
      - series: wazuh_dashboard_up{job="security-core"}
        values: "0+0x8"
      - series: wazuh_api_up{job="security-core"}
        values: "0+0x8"
    alert_rule_test:
      - eval_time: 1m
        alertname: WazuhManagerDown
        exp_alerts:
          - exp_labels:
              job: security-core
              severity: critical
              component: wazuh-manager
      - eval_time: 1m
        alertname: WazuhManagerDaemonDown
        exp_alerts:
          - exp_labels:
              job: security-core
              daemon: wazuh-analysisd
              severity: critical
              component: wazuh-manager
      - eval_time: 1m
        alertname: WazuhIndexerDown
        exp_alerts:
          - exp_labels:
              job: security-core
              severity: critical
              component: wazuh-indexer
      - eval_time: 1m
        alertname: WazuhDashboardDown
        exp_alerts:
          - exp_labels:
              job: security-core
              severity: warning
              component: wazuh-dashboard
      - eval_time: 1m
        alertname: WazuhAPIDown
        exp_alerts:
          - exp_labels:
              job: security-core
              severity: critical
              component: wazuh-api

  - name: metrics-missing-alert
    interval: 15s
    input_series:
      - series: wazuh_manager_up{job="security-core"}
        values: "1+0x8"
      - series: wazuh_indexer_up{job="security-core"}
        values: "1+0x8"
      - series: wazuh_dashboard_up{job="security-core"}
        values: "1+0x8"
    alert_rule_test:
      - eval_time: 1m
        alertname: WazuhPlatformMetricsMissing
        exp_alerts:
          - exp_labels:
              job: security-core
              severity: critical
              component: wazuh-platform

  - name: metrics-stale-alert
    interval: 15s
    input_series:
      - series: node_textfile_mtime_seconds{job="security-core",file="/var/lib/prometheus/node-exporter/wazuh_platform.prom"}
        values: "0+0x8"
    alert_rule_test:
      - eval_time: 2m
        alertname: WazuhPlatformMetricsStale
        exp_alerts:
          - exp_labels:
              job: security-core
              file: /var/lib/prometheus/node-exporter/wazuh_platform.prom
              severity: critical
              component: wazuh-platform
YAML

echo "===== TEST FILE SYNTAX CHECK ====="
python3 -c "import yaml; yaml.safe_load(open(\"/tmp/wazuh-platform-alerts.test.yml\")); print(\"YAML_SYNTAX=OK\")"
echo "===== TEST FILE DETAILS ====="
stat -c "%A %U:%G %s bytes %n" /tmp/wazuh-platform-alerts.test.yml
'
