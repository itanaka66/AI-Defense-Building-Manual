find /var/ossec/logs/alerts -maxdepth 2 -type f -printf '%i %s %TY-%Tm-%Td %TH:%TM:%TS %p\n' | sort -k3,4
