python3 -m py_compile \
  /tmp/wazuh-collector-hardening-test.py \
  && echo "PYTHON COMPILE: PASS"

sed -n '311,375p' \
  /tmp/wazuh-collector-hardening-test.py
