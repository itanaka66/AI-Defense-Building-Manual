find /etc/wazuh-indexer/opensearch-security -maxdepth 1 -type f -printf '%f  %TY-%Tm-%Td %TH:%TM  %m\n' | sort
