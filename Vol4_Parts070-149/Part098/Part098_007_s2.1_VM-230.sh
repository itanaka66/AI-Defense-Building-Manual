set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

echo "===== DEFENSE POLICY ====="
sed -n '1,300p' "$SHADOW/app/agents/defense_policy.py"

echo
echo "===== INCIDENT CORRELATION ====="
sed -n '1,300p' "$SHADOW/app/agents/incident_correlation.py"

echo
echo "===== RESPONSE SCHEMA ====="
sed -n '1,280p' "$SHADOW/app/schemas/security_analysis_response.py"
