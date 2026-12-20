# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 9: Failures When Saving the State, and a File Descriptor Fix
# Section: 9.4 Testing the Fix on a Temporary Copy
# Run on: security-core VM 220 (root)
# Script 5 of chapter 9 in this part

sed \
  's|/usr/local/lib/wazuh-collector/collector.py|/tmp/collector_step330_28d.py|' \
  /tmp/test_step330_28b.py \
  > /tmp/test_step330_28e.py

python3 /tmp/test_step330_28e.py
