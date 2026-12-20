# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 5: Unicode Format Characters and Timestamp Length
# Section: 5.3 Removing Format Characters
# Run on: security-core VM 220 (root)
# Script 5 of chapter 5 in this part

cp -a /tmp/wazuh-collector-hardening-test.py \
  /tmp/wazuh-collector-hardening-test.py.backup-before-unicode-fix-20261118

sha256sum \
  /tmp/wazuh-collector-hardening-test.py \
  /tmp/wazuh-collector-hardening-test.py.backup-before-unicode-fix-20261118
