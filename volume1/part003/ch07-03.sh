# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 7: A Dedicated User and Read-Only Permissions
# Section: 7.2 Creating the Dedicated Service User
# Run on: security-core VM 220 (root)
# Script 3 of chapter 7 in this part

echo "===== USER ====="
getent passwd wazuh-collector

echo
echo "===== GROUPS ====="
id wazuh-collector
