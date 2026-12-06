grep -nEi 'plugins\.security\.audit\.(type|endpoints)|audit.*(type|endpoint)' /etc/wazuh-indexer/opensearch.yml /etc/wazuh-indexer/opensearch-security/opensearch.yml 2>/dev/null
