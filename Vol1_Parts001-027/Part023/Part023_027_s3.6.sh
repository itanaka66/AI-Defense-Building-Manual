grep -RniE 'plugins\.security\.audit\.type|internal_opensearch|external_opensearch|audit.*type' /etc/wazuh-indexer /usr/share/wazuh-indexer 2>/dev/null | head -80
