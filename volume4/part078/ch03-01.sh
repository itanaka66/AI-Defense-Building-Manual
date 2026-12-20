# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 78 — Chapter 3: The Execution Gateway
# Section: 3.1 Whether Approval and Execution Are Separate
# Run on: VM 230
# Script 1 of chapter 3 in this part

set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. APPROVAL SERVICE CALL SITES ====="
grep -RInE --include='*.py' \
  'decide_action|approve_action|reject_action' \
  app/api app/services app/agents || true

echo
echo "===== 2. DEFENSIVE ACTION EXECUTION REFERENCES ====="
grep -RInE --include='*.py' \
  'TEMPORARY_BLOCK_IP|iptables|ip6tables|nftables|firewall-cmd|subprocess\.(run|Popen|call)|os\.system|create_subprocess' \
  app/api app/services app/agents || true

echo
echo "===== 3. APPROVAL ROUTER IMPLEMENTATION ====="
sed -n '1,150p' app/api/approvals.py

echo
echo "===== 4. APPROVAL SERVICE IMPLEMENTATION ====="
sed -n '1,180p' app/services/action_approval.py

echo
echo "===== 5. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState -p NRestarts
