# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 1: Improving Shutdown Handling
# Section: 1.4 Checking the Difference from Production
# Run on: security-core VM 220 (root)
# Script 10 of chapter 1 in this part

diff -u \
  /usr/local/lib/wazuh-collector/collector.py \
  /tmp/wazuh-collector-hardening-test.py \
  | grep -E '^(---|\+\+\+|@@|[+-][^+-])' \
  | head -120
