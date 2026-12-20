# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 3: Exception Handling for stat()
# Section: 3.1 The Problem
# Run on: security-core VM 220 (root)
# Script 3 of chapter 3 in this part

cp -a \
  /tmp/wazuh-collector-hardening-test.py \
  /tmp/wazuh-collector-hardening-test.py.backup-before-stat-hardening-20261118 \
&& sha256sum \
  /tmp/wazuh-collector-hardening-test.py \
  /tmp/wazuh-collector-hardening-test.py.backup-before-stat-hardening-20261118
