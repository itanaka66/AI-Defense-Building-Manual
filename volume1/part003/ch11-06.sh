# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 11: Checking Operation with Real Alerts
# Section: 11.4 Generating a Real Alert
# Run on: security-core VM 220 (root)
# Script 6 of chapter 11 in this part

echo "===== WAZUH LOG INPUT CONFIG ====="
grep -n -A 8 -B 3 '<localfile>' /var/ossec/etc/ossec.conf
