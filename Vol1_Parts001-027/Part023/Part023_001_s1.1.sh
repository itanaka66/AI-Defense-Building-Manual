find /var/log/wazuh-indexer -maxdepth 2 -type f \( -iname '*audit*' -o -iname '*security*' \) -printf '%p  %TY-%Tm-%Td %TH:%TM  %s bytes\n' 2>/dev/null | sort
