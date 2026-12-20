# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 4: Adding the Notification Option to the Monitoring CLI
# Section: 4.2 Adding --enqueue-notifications
# Run on: VM 230
# Script 5 of chapter 4 in this part

cd /opt/ai-defense-manager

echo "===== DEPENDENCY MONITOR CLI TESTS ====="
sed -n '1,240p' tests/test_dependency_monitor_cli.py

echo
echo "===== CLI FUNCTION REFERENCES ====="
grep -R -n \
  --exclude-dir=__pycache__ \
  -E 'run_monitor_with_history|dependency_monitor\.main|--history-db' \
  app tests

echo
echo "===== WORKING TREE STATUS ====="
git status --short 2>/dev/null || echo "GIT_STATUS_UNAVAILABLE"
