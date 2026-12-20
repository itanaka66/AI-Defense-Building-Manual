# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 53 — Chapter 2: APIs, Storage and Exposure
# Section: 2.2 Routes and the Boundary of Action Execution
# Run on: VM 230
# Script 2 of chapter 2 in this part

echo "===== VM230: API ROUTE AND ACTION EXECUTION BOUNDARY AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- Wazuh API routes ---"
nl -ba app/api/wazuh.py | sed -n '1,240p'

echo
echo "--- Analysis API routes ---"
nl -ba app/api/analysis.py | sed -n '1,240p'

echo
echo "--- Action schema ---"
nl -ba app/schemas/action.py | sed -n '1,180p'

echo
echo "--- All references to history persistence ---"
grep -RInE 'save_analysis|initialize_database' app \
  --include='*.py' || true

echo
echo "--- Action execution / gateway references ---"
grep -RInEi 'execute_action|action_gateway|firewall|iptables|nft|block_ip|rollback|approve|approval' app \
  --include='*.py' || true

echo
echo "--- API route registration and middleware ---"
grep -RInE 'include_router|add_middleware|Depends\(|APIKey|HTTPBearer|OAuth2|CORSMiddleware' app \
  --include='*.py' || true

echo
echo "SOURCE_MODIFIED=NO"
echo "DATABASE_REQUESTED=NO"
echo "OLLAMA_REQUESTED=NO"
echo "LIVE_ALERTS_REQUESTED=NO"
