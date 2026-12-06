echo "===== FUNCTION DEFINITIONS ====="
grep -nE '^(def |if __name__)' \
  /usr/local/lib/wazuh-collector/collector.py

echo
echo "===== UNEXPECTED SHELL COMMAND CHECK ====="
if grep -nE '^(chmod|chown|apt-get|cat >|root@security-core)' \
  /usr/local/lib/wazuh-collector/collector.py; then
    echo "WARNING: unexpected shell text found"
else
    echo "PASS: no obvious shell command contamination"
fi

echo
echo "===== COMPILE CHECK ====="
python3 -m py_compile \
  /usr/local/lib/wazuh-collector/collector.py \
  && echo "PASS"
