find /var/ossec/logs/alerts/2026/Nov -maxdepth 1 -type f -printf '%TY-%Tm-%Td %TH:%TM:%TS | inode=%i | size=%s | %f\n' | sort
