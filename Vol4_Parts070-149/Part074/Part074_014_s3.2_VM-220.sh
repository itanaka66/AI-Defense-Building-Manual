echo "===== WAZUH CHECKPID IMPLEMENTATION ====="
grep -n -A55 -B8 'checkpid()' /var/ossec/bin/wazuh-control

echo
echo "===== WAZUH DAEMON LIST DEFINITIONS ====="
grep -n -E '^(DAEMONS|SDAEMONS|CDAEMONS|OP_SDAEMONS|MAX_ITERATION)=' \
  /var/ossec/bin/wazuh-control
