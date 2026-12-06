python3 -m py_compile \
  /tmp/wazuh-collector-hardening-test.py \
&& sed -n '335,375p' \
  /tmp/wazuh-collector-hardening-test.py
