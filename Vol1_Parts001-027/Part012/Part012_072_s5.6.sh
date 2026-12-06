journalctl -u wazuh-indexer -n 100 --no-pager | grep -Ei 'security plugin|initialized|authentication|backend role|internal user database' | tail -20
