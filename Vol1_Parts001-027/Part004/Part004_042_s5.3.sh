python3 -m py_compile \
  /tmp/wazuh-collector-hardening-test.py \
&& echo "Python syntax: PASS"

sed -n '455,555p' \
  /tmp/wazuh-collector-hardening-test.py
