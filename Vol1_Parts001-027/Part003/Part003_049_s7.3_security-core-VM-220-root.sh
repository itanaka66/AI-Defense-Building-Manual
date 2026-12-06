setfacl -m u:wazuh-collector:--x /var/ossec/logs
setfacl -m u:wazuh-collector:--x /var/ossec/logs/alerts
setfacl -m u:wazuh-collector:r-- /var/ossec/logs/alerts/alerts.json
setfacl -m d:u:wazuh-collector:r-x /var/ossec/logs/alerts
