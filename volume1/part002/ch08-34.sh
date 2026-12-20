# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.9 Applying the Rules to the Manager
# Run on: the Proxmox host (root@pve)
# Script 34 of chapter 8 in this part

qm guest exec 220 -- bash -c '
echo "===== WAZUH AGENT STATUS ====="
/var/ossec/bin/agent_control -lc

echo
echo "===== MANAGER RECENT ERRORS ====="
journalctl -u wazuh-manager --since "5 minutes ago" --no-pager \
  | grep -Ei "error|critical|failed" \
  | tail -n 30 || true
'
