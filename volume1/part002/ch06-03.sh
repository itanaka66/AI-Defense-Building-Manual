# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 6: Correlation Detection of Authentication Failures
# Section: 6.3 Checking How Correlation Rules Are Written
# Run on: the Proxmox host (root@pve)
# Script 3 of chapter 6 in this part

qm guest exec 220 -- bash -c '
echo "===== WAZUH CORRELATION RULE EXAMPLES ====="
grep -R -n -B 3 -A 8 \
  "frequency=.*timeframe=" \
  /var/ossec/ruleset/rules \
  --include="*.xml" | head -n 100
'
