# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 2: Protecting File Opening at Rotation
# Section: 2.3 Replacing the Call for Incomplete Lines
# Run on: security-core VM 220 (root)
# Script 8 of chapter 2 in this part

sed -n '495,555p' \
  /tmp/wazuh-collector-hardening-test.py

echo
echo "=== EOF ROTATION ==="

sed -n '580,635p' \
  /tmp/wazuh-collector-hardening-test.py
