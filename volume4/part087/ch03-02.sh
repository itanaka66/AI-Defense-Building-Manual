# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 87 — Chapter 3: Keeping History from the Monitoring CLI
# Section: 3.1 Integration Tests
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== FULL TEST SUITE ====="
/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v 2>&1 \
  | tail -45

echo
echo "===== DEPENDENCY MONITOR CLI SOURCE ====="
sed -n '1,220p' app/cli/dependency_monitor.py

echo
echo "===== HISTORY INTEGRATION REFERENCES ====="
grep -R -n --exclude-dir=venv --exclude='*.pyc' \
  -E 'run_monitor_with_history|record_dependency_check|initialize_dependency_history' \
  app tests | head -35

echo
echo "===== CHECK COMPLETE ====="
