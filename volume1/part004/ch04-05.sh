# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 4: Building It into the Reading Loop
# Section: 4.1 Checking and Backing Up the Loop Before the Change
# Run on: security-core VM 220 (root)
# Script 5 of chapter 4 in this part

cp -a \
  /tmp/wazuh-collector-hardening-test.py \
  /tmp/wazuh-collector-hardening-test.py.backup-before-loop-20261118

sha256sum \
  /tmp/wazuh-collector-hardening-test.py \
  /tmp/wazuh-collector-hardening-test.py.backup-before-loop-20261118
