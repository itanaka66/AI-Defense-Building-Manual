python3 -m py_compile /tmp/wazuh-collector-hardening-test.py &&
echo "PASS: Python syntax" &&
grep -nE 'ON CONFLICT|SELECT |UPDATE |DELETE |full_log|password|command' \
  /tmp/wazuh-collector-hardening-test.py || true
