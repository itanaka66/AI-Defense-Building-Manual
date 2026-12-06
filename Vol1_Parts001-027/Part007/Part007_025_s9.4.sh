sed \
  's|/usr/local/lib/wazuh-collector/collector.py|/tmp/collector_step330_28d.py|' \
  /tmp/test_step330_28b.py \
  > /tmp/test_step330_28e.py

python3 /tmp/test_step330_28e.py
