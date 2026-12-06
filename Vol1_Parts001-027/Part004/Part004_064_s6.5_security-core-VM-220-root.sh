python3 -m py_compile \
  /tmp/wazuh-collector-hardening-test.py \
  && echo "PYTHON COMPILE: PASS"

sha256sum /tmp/wazuh-collector-hardening-test.py

stat -c 'owner=%U:%G mode=%a size=%s modified=%y' \
  /tmp/wazuh-collector-hardening-test.py
