find /var/log/wazuh-indexer -maxdepth 2 -type f -printf '%f  %m  %u:%g\n' 2>/dev/null | sort
