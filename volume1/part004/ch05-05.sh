# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 5: Not Leaving Data Unread at Rotation
# Section: 5.2 Detecting Rotation at EOF
# Run on: security-core VM 220 (root)
# Script 5 of chapter 5 in this part

python3 -m py_compile \
  /tmp/wazuh-collector-hardening-test.py \
&& echo "Python syntax: PASS"

sed -n '440,535p' \
  /tmp/wazuh-collector-hardening-test.py
