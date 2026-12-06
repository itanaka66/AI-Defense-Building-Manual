find /etc/wazuh-indexer/certs -maxdepth 1 -type f -printf '%f  %m  %u:%g\n' | sort
