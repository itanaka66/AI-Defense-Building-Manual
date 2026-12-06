find /etc/wazuh-indexer -maxdepth 3 -type f \( -iname '*admin*.pem' -o -iname '*admin*.crt' -o -iname '*admin*.key' \) -printf '%p  %m  %u:%g\n' | sort
