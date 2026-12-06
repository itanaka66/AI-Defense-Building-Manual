find /var/ossec/logs/alerts -type f -printf '%i %s %TY-%Tm-%Td %TH:%TM:%TS %p\n' | sort -k3,4
