journalctl -u wazuh-collector.service \
  --since "2026-11-18 11:00:48 UTC" \
  --no-pager \
  -p warning..emerg \
  -o cat \
  | awk 'NF { print; count++ }
         END { print "Non-empty warning/error lines:", count+0 }'
