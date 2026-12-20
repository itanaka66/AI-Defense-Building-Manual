# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 9: Fixing the Startup Processing
# Section: 9.1 Startup That Prefers the Current File
# Run on: security-core VM 220 (root)
# Script 1 of chapter 9 in this part

set -e

cp -a \
  /tmp/wazuh-collector-hardening-test.py \
  /tmp/wazuh-collector-hardening-test.py.backup-before-startup-permission-fix-20261119

sha256sum \
  /tmp/wazuh-collector-hardening-test.py \
  /tmp/wazuh-collector-hardening-test.py.backup-before-startup-permission-fix-20261119
