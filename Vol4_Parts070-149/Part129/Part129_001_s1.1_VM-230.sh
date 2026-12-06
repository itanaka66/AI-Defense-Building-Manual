# Run on: ai-defense-manager VM
# Run as: root
# Purpose: port the Wazuh API edge case tests to the shadow and check their content
# Changes: one test file added to the shadow; production not changed

cp /opt/ai-defense-manager/tests/test_wazuh_api_edges.py \
  /var/tmp/ai-defense-manager-shadow/tests/test_wazuh_api_edges.py &&
chgrp ai-defense /var/tmp/ai-defense-manager-shadow/tests/test_wazuh_api_edges.py &&
python -m py_compile \
  /var/tmp/ai-defense-manager-shadow/tests/test_wazuh_api_edges.py &&
sed -n '1,280p' \
  /var/tmp/ai-defense-manager-shadow/tests/test_wazuh_api_edges.py
