# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 34 — Chapter 1: Investigating the Current State
# Section: 1.1 Services and Disks
# Run on: VM 220
# Script 1 of chapter 1 in this part

echo "===== WAZUH RELATED SERVICES ====="
systemctl list-units --type=service --all --no-pager | grep -Ei 'wazuh|opensearch|indexer|filebeat|dashboard'

echo "===== INSTALLED WAZUH PACKAGES ====="
dpkg-query -W -f='${Package} ${Status} ${Version}\n' 2>/dev/null | grep -Ei 'wazuh|opensearch|filebeat'

echo "===== FILESYSTEM USAGE ====="
df -hT

echo "===== MEMORY ====="
free -h
