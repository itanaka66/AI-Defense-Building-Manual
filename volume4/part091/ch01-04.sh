# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 1: Checking the Current Design
# Run on: VM 230
# Script 4 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== ACTIVE MONITOR SERVICE ====="
systemctl cat ai-defense-dependency-monitor.service

echo
echo "===== ACTIVE MONITOR TIMER ====="
systemctl cat ai-defense-dependency-monitor.timer

echo
echo "===== CLI TESTS ====="
sed -n '1,150p' tests/test_dependency_monitor_cli.py

echo
echo "===== HISTORY INTEGRATION TESTS ====="
sed -n '1,150p' tests/test_dependency_monitor_history_integration.py

echo
echo "===== CURRENT PRODUCTION DB METADATA ====="
stat -c 'size=%s bytes mode=%a owner=%U:%G' data/ai-defense.db
