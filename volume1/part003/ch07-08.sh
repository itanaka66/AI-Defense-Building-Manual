# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 7: A Dedicated User and Read-Only Permissions
# Section: 7.4 Confirming That Access Is Read-Only
# Run on: security-core VM 220 (root)
# Script 8 of chapter 7 in this part

echo "===== READ TEST ====="
runuser -u wazuh-collector -- test -r /var/ossec/logs/alerts/alerts.json \
  && echo "PASS: readable" || echo "FAIL: not readable"

echo
echo "===== WRITE TEST ====="
runuser -u wazuh-collector -- test -w /var/ossec/logs/alerts/alerts.json \
  && echo "FAIL: writable" || echo "PASS: not writable"

echo
echo "===== ACTUAL READ TEST ====="
runuser -u wazuh-collector -- head -c 1 /var/ossec/logs/alerts/alerts.json >/dev/null \
  && echo "PASS: file content readable" || echo "FAIL: cannot read file"
