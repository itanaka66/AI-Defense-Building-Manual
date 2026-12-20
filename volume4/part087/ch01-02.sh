# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 87 — Chapter 1: The History and Detection Module
# Section: 1.1 The Current Design
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== DEPENDENCY MONITOR SERVICE ====="
sed -n '1,220p' app/services/dependency_monitor.py

echo
echo "===== DEPENDENCY MONITOR CLI ====="
sed -n '1,180p' app/cli/dependency_monitor.py

echo
echo "===== DATABASE CONNECTION ====="
sed -n '1,155p' app/services/analysis_history.py

echo
echo "===== AUDIT LOG WRITER ====="
sed -n '240,310p' app/services/analysis_history.py

echo
echo "===== DEPENDENCY MONITOR TESTS ====="
sed -n '1,260p' tests/test_dependency_monitor.py
sed -n '1,200p' tests/test_dependency_monitor_cli.py

echo
echo "===== SOURCE INSPECTION COMPLETE ====="
