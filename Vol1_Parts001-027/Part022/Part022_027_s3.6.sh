find /etc/wazuh-indexer -maxdepth 3 -type f \( -iname '*internal_users*' -o -iname '*roles*' -o -iname '*security*' \) -printf '%p\n' | sort
