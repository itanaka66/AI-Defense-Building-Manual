# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 6: Correlation Detection of Authentication Failures
# Section: 6.10 Checking That the Agents Reconnect
# Run on: the Proxmox host (root@pve)
# Script 10 of chapter 6 in this part

qm guest exec 220 -- bash -c '
echo "===== WAZUH AGENTS ====="
/var/ossec/bin/agent_control -lc

echo
echo "===== MANAGER ERRORS ====="
journalctl -u wazuh-manager --since "2026-11-18 06:32:20" --no-pager \
  | grep -Ei "error|critical|failed|started|running" \
  | tail -n 30
'
