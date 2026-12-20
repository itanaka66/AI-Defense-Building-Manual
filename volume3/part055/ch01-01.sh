# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 55 — Chapter 1: Integration Checks
# Section: 1.1 Integration of Masking, Approval and Input
# Run on: VM 230
# Script 1 of chapter 1 in this part

echo "===== VM230: AI DEFENSE FINAL INTEGRATION AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- 1. Sanitizer integration points ---"
grep -RInE \
  'sanitize_event_summary|sanitize_analysis_text|_convert_alert|event_summary=|rule_description=' \
  app --include='*.py'

echo
echo "--- 2. AI analysis trust boundary ---"
nl -ba app/services/ai_analysis.py | sed -n '1,260p'

echo
echo "--- 3. Analysis persistence and approval policy ---"
nl -ba app/services/analysis_history.py | sed -n '100,260p'

echo
echo "--- 4. Proposal validation ---"
nl -ba app/schemas/analysis_proposal.py | sed -n '1,180p'

echo
echo "--- 5. Wazuh API response boundary ---"
nl -ba app/api/wazuh.py | sed -n '1,130p'

echo
echo "--- 6. Potential action execution paths ---"
grep -RInE \
  'subprocess|os\.system|create_subprocess|iptables|nftables|firewall|execute_action|ActionGateway|action_gateway|approve_action|approval' \
  app --include='*.py' 2>/dev/null | head -200

echo
echo "--- 7. Modified source integrity and permissions ---"
stat -c '%n OWNER=%U GROUP=%G MODE=%a' \
  app/services/wazuh_relay.py \
  app/services/event_sanitizer.py \
  app/services/ai_analysis.py \
  app/services/analysis_history.py \
  app/schemas/analysis_proposal.py

sha256sum \
  app/services/wazuh_relay.py \
  app/services/event_sanitizer.py \
  app/services/ai_analysis.py \
  app/services/analysis_history.py \
  app/schemas/analysis_proposal.py

echo
echo "--- 8. Runtime status ---"
systemctl is-active ai-defense-manager.service
ss -lntp | grep '127.0.0.1:8000' || true

echo
echo "FILES_MODIFIED=NO"
echo "REAL_WAZUH_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "DATABASE_ACCESSED=NO"
echo "SERVICE_RESTARTED=NO"
