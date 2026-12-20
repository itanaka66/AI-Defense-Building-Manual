# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 11: Checking Operation with Real Alerts
# Section: 11.2 Checking the Rule Used for the Test
# Run on: security-core VM 220 (root)
# Script 2 of chapter 11 in this part

echo "===== TEST RULE 100104 ====="
grep -n -A 12 -B 3 '100104' \
  /var/ossec/etc/rules/local_rules.xml
