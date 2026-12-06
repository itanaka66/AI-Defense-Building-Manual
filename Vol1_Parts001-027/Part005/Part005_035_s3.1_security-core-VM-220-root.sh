cp -a \
  /tmp/wazuh-collector-hardening-test.py \
  /tmp/wazuh-collector-hardening-test.py.backup-before-stat-hardening-20261118 \
&& sha256sum \
  /tmp/wazuh-collector-hardening-test.py \
  /tmp/wazuh-collector-hardening-test.py.backup-before-stat-hardening-20261118
