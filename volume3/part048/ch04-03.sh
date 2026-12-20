# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 48 — Chapter 4: Rewriting the Two Files
# Section: 4.2 Reading the Function Definitions
# Run on: VM 230
# Script 3 of chapter 4 in this part

echo "===== AI ANALYSIS SOURCE ====="
cd /opt/ai-defense-manager

nl -ba app/services/ai_analysis.py | sed -n '1,125p'

echo
echo "===== WAZUH RELAY IMPORTS AND CONVERSION ====="
nl -ba app/services/wazuh_relay.py | sed -n '1,110p'

echo
echo "===== AI ANALYSIS ERROR DEFINITION ====="
grep -R -n -E 'class AIAnalysisError|AIAnalysisError' app/services/ai_analysis.py app/

echo
echo "===== ORIGINAL BACKUP HASH COMPARISON ====="
sha256sum \
  app/services/wazuh_relay.py \
  /var/backups/ai-defense-manager/20261123-031115/app/services/wazuh_relay.py \
  app/services/ai_analysis.py \
  /var/backups/ai-defense-manager/20261123-031115/app/services/ai_analysis.py

echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
