# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 7: Making the State File and inode Handling Strict
# Section: 7.1 The Problems
# Run on: security-core VM 220 (root)
# Script 4 of chapter 7 in this part

cp -a \
  /tmp/wazuh-collector-hardening-test.py \
  /tmp/wazuh-collector-hardening-test.py.backup-before-inode-fix-20261118

sha256sum \
  /tmp/wazuh-collector-hardening-test.py \
  /tmp/wazuh-collector-hardening-test.py.backup-before-inode-fix-20261118
