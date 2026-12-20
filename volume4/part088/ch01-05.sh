# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 88 — Chapter 1: The Current Design
# Run on: VM 230
# Script 5 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== DEPENDENCY HISTORY: COMPLETE WRITE FUNCTION ====="
sed -n '57,190p' app/services/dependency_history.py

echo
echo "===== DEPENDENCY MONITOR CLI ====="
sed -n '1,240p' app/cli/dependency_monitor.py

echo
echo "===== HISTORY INTEGRATION TEST FIXTURES ====="
sed -n '1,180p' tests/test_dependency_monitor_history_integration.py

echo
echo "===== PROJECT TEST CONFIGURATION ====="
find . -maxdepth 2 -type f \
  \( -name 'pyproject.toml' -o -name 'pytest.ini' -o -name 'setup.cfg' \) \
  -print
