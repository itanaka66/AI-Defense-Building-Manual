# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 86 — Chapter 1: Building the Monitoring Components
# Section: 1.1 How Connections Currently Work
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== DEPENDENCY CONFIGURATION ====="
sed -n '1,100p' app/core/config.py

echo
echo "===== OLLAMA REQUEST IMPLEMENTATION ====="
sed -n '75,145p' app/services/ai_analysis.py

echo
echo "===== WAZUH RELAY REQUEST IMPLEMENTATION ====="
sed -n '125,205p' app/services/wazuh_relay.py

echo
echo "===== WAZUH API ERROR HANDLING ====="
sed -n '1,90p' app/api/wazuh.py

echo
echo "===== EXISTING HEALTH / READINESS ====="
sed -n '1,180p' app/services/readiness.py
grep -n -A25 -B5 'def health\\|def ready\\|@app.get("/health")\\|@app.get("/ready")' app/main.py

echo
echo "===== DEPENDENCY SOURCE INSPECTION COMPLETE ====="
