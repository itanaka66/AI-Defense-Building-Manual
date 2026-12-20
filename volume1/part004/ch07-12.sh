# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 7: Making the State File and inode Handling Strict
# Section: 7.4 Fixing the inode at Rotation
# Run on: security-core VM 220 (root)
# Script 12 of chapter 7 in this part

python3 -m py_compile \
  /tmp/wazuh-collector-hardening-test.py \
  && echo "PYTHON COMPILE: PASS"

sed -n '465,515p' \
  /tmp/wazuh-collector-hardening-test.py
