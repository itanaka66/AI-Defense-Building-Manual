echo "=== EVENT ID IMPLEMENTATION ==="

grep -n -B 8 -A 18 \
  -E 'event_id|UniqueViolation|23505|ON CONFLICT' \
  /usr/local/lib/wazuh-collector/collector.py
