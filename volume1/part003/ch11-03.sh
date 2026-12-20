# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 11: Checking Operation with Real Alerts
# Section: 11.2 Checking the Rule Used for the Test
# Run on: security-core VM 220 (root)
# Script 3 of chapter 11 in this part

echo "===== PARENT RULE 100100 ====="
grep -n -A 15 -B 5 'id="100100"' \
  /var/ossec/etc/rules/local_rules.xml

echo
echo "===== POSTGRESQL DECODER ====="
grep -R -n -A 12 -B 3 \
  'POSTGRESQL_WARNING\|POSTGRESQL_' \
  /var/ossec/etc/decoders /var/ossec/etc/rules
