# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 9: Exception Handling for File Operations and Final Checks
# Section: 9.2 Fixing How Rotated Files Are Opened
# Run on: security-core VM 220 (root)
# Script 6 of chapter 9 in this part

python3 -m py_compile \
  /tmp/wazuh-collector-hardening-test.py \
&& sed -n '335,375p' \
  /tmp/wazuh-collector-hardening-test.py
