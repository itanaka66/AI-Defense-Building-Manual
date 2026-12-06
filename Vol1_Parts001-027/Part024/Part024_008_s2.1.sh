find /usr/share/wazuh-indexer/plugins/opensearch-security -maxdepth 2 -type f \( -name '*.jar' -o -name 'plugin-descriptor.properties' \) -printf '%f\n' | sort
