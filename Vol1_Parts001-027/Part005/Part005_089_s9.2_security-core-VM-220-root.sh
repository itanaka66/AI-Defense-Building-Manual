find /var/ossec/logs/alerts/2026/Nov \
  -maxdepth 1 -type f \
  -printf '%f | inode=%i | size=%s bytes\n' \
  | sort
