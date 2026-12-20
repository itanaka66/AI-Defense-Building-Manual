# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 11: Validating the Read Position at Startup
# Section: 11.3 The Fix
# Run on: security-core VM 220 (root)
# Script 3 of chapter 11 in this part

echo "=== OPEN INITIAL FILE ==="
sed -n '340,410p' /tmp/wazuh-collector-step330-test.py

echo
echo "=== STATE SAVE AND LOAD ==="
sed -n '249,313p' /tmp/wazuh-collector-step330-test.py
