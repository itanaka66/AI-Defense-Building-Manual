# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 79 — Chapter 1: Adding Production DB Connections to the Gateway
# Section: 1.3 Checking That It Was Applied
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== INITIALIZE_DATABASE ====="
sed -n '108,130p' app/services/analysis_history.py

echo "===== EXECUTION GATEWAY END ====="
tail -45 app/services/execution_gateway.py

echo "===== TEST FILE END ====="
tail -20 tests/test_execution_gateway.py

echo "===== SERVICE ====="
systemctl is-active ai-defense-manager.service
