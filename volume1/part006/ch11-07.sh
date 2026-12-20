# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 11: Validating the Read Position at Startup
# Section: 11.5 Checking the Diff and Production
# Run on: security-core VM 220 (root)
# Script 7 of chapter 11 in this part

diff -u \
  /usr/local/lib/wazuh-collector/collector.py \
  /tmp/wazuh-collector-step330-test.py

echo "DIFF_EXIT_CODE=$?"
