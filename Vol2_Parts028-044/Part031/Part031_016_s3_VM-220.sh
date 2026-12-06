systemctl is-active wazuh-collector.service; runuser -u wazuh-collector -- test -r /var/ossec/logs/alerts/alerts.json; echo "ALERT_READABLE=$?"
