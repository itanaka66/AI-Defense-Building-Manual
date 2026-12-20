# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 5: Not Leaving Data Unread at Rotation
# Section: 5.1 The Problem
# Run on: security-core VM 220 (root)
# Script 3 of chapter 5 in this part

cp -a \
  /tmp/wazuh-collector-hardening-test.py \
  /tmp/wazuh-collector-hardening-test.py.backup-before-rotation-20261118

sha256sum \
  /tmp/wazuh-collector-hardening-test.py \
  /tmp/wazuh-collector-hardening-test.py.backup-before-rotation-20261118
