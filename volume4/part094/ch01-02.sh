# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 94 — Chapter 1: Checking the Current Design
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== SECURITY ANALYSIS ORCHESTRATOR ====="
sed -n '1,280p' app/agents/security_analysis_orchestrator.py

echo
echo "===== ANALYSIS SCHEMAS ====="
sed -n '1,260p' app/schemas/security_analysis_response.py
sed -n '1,240p' app/schemas/analysis.py

echo
echo "===== ANALYSIS PROPOSAL SCHEMA ====="
sed -n '1,240p' app/schemas/analysis_proposal.py

echo
echo "===== ANALYSIS API ====="
sed -n '1,300p' app/api/analysis.py

echo
echo "===== ANALYSIS HISTORY SERVICE ====="
sed -n '1,280p' app/services/analysis_history.py

echo
echo "===== EXISTING AGENT INTERFACES ====="
for f in app/agents/log_analysis.py app/agents/threat_analysis.py \
         app/agents/incident_correlation.py app/agents/defense_policy.py; do
  echo "--- $f"
  sed -n '1,220p' "$f"
done

echo
echo "===== MAIN ROUTER REGISTRATION ====="
sed -n '1,260p' app/main.py
