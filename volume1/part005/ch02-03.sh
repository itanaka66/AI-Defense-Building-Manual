# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 2: Protecting File Opening at Rotation
# Section: 2.1 The Problem
# Run on: security-core VM 220 (root)
# Script 3 of chapter 2 in this part

cp -a \
  /tmp/wazuh-collector-hardening-test.py \
  /tmp/wazuh-collector-hardening-test.py.backup-before-rotation-open-fix-20261118

sha256sum \
  /tmp/wazuh-collector-hardening-test.py \
  /tmp/wazuh-collector-hardening-test.py.backup-before-rotation-open-fix-20261118
