diff -u \
  /usr/local/lib/wazuh-collector/collector.py \
  /tmp/wazuh-collector-hardening-test.py \
  | grep -E '^(---|\+\+\+|@@|[+-][^+-])' \
  | head -120
