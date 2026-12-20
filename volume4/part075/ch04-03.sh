# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 75 — Chapter 4: Strengthening the IP Blocking Conditions
# Section: 4.2 How the Current Defense Decision Works
# Run on: VM 230
# Script 3 of chapter 4 in this part

ROOT=/opt/ai-defense-manager
cd "$ROOT" || exit 1

echo "===== 1. SECURITY EVENT SCHEMA ====="
sed -n '1,240p' app/schemas/security_event.py

echo
echo "===== 2. AI PROPOSAL SCHEMA ====="
sed -n '1,200p' app/schemas/analysis_proposal.py

echo
echo "===== 3. ACTION PROPOSAL SCHEMA ====="
sed -n '1,180p' app/schemas/action.py

echo
echo "===== 4. INCIDENT CORRELATION IMPLEMENTATION ====="
sed -n '1,300p' app/agents/incident_correlation.py

echo
echo "===== 5. WAZUH EVENT SEVERITY CONVERSION ====="
grep -n -A35 -B10 'def _severity\|def _convert_alert' app/services/wazuh_relay.py

echo
echo "READ_ONLY_INSPECTION=COMPLETE"
