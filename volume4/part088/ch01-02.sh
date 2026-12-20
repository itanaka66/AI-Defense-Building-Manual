# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 88 — Chapter 1: The Current Design
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== EXECUTION GATEWAY: NOTIFY / EXECUTION ====="
grep -n -B 8 -A 18 -E \
  'def .*execute|def .*resolve|action_type|notify|succeeded|execution' \
  app/services/execution_gateway.py | head -180

echo
echo "===== APPROVAL SERVICE ====="
grep -n -B 6 -A 16 -E \
  'def |approve|reject|execution|audit|status' \
  app/services/action_approval.py | head -160

echo
echo "===== EXECUTION AND NOTIFY CALL SITES ====="
grep -RInE \
  'execute_approved|execute_action|notify|execution_gateway' \
  app --include='*.py' | head -120

echo
echo "===== NOTIFICATION CONFIGURATION KEYS ====="
grep -nEi \
  'slack|webhook|smtp|email|telegram|notification|notify' \
  app/core/config.py
