# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 8: Creating the Collector
# Section: 8.6 Checking the Created File
# Run on: security-core VM 220 (root)
# Script 11 of chapter 8 in this part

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
