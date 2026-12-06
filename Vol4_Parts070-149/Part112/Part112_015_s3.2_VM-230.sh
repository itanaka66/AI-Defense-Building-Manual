# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check that the shadow execution API and gateway have no calls to external operations
# Changes: none (read-only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

echo "===== EXECUTION API CALLS ====="
grep -nE '^[[:space:]]*(from |import |def |async def |return |[a-zA-Z_].*_execution)' \
  app/api/executions.py

echo "===== GATEWAY EXTERNAL OPERATION REFERENCES ====="
grep -nEi \
  'subprocess|Popen|os\.system|execv|iptables|nftables|firewall-cmd|socket\.|requests\.|httpx\.|urllib|kubectl|ssh ' \
  app/services/execution_gateway.py app/api/executions.py \
  || true
