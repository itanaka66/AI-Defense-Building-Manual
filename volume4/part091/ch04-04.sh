# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 4: Adding the Notification Option to the Monitoring CLI
# Section: 4.1 The Current Monitoring Service
# Run on: VM 230
# Script 4 of chapter 4 in this part

cd /opt/ai-defense-manager

echo "===== DEPENDENCY HISTORY IMPLEMENTATION ====="
sed -n '1,280p' app/services/dependency_history.py

echo
echo "===== HISTORY TABLE REFERENCES ====="
grep -R -n -E \
  'dependency_monitor_history|dependency_monitor_state|record_dependency_check|enqueue_dependency_transition' \
  app/services app/cli tests/test_dependency_history.py \
  | head -100

echo
echo "===== HISTORY TESTS: TRANSITION CASES ====="
grep -n -A18 -B5 -E \
  'transition|down|recovery|enqueue_notifications|notification' \
  tests/test_dependency_history.py | head -160
