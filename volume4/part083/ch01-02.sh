# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 83 — Chapter 1: Reviewing the Execution Gateway
# Section: 1.1 How Cancellation, Recovery and Timeouts Work
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. RECOVERY API ====="
sed -n '1,180p' app/api/recovery.py

echo
echo "===== 2. TIMEOUT CALL SITES ====="
grep -RInE 'expire_stale_executions(_from_database)?' \
  app tests \
  --include='*.py'

echo
echo "===== 3. CANCELLATION CALL SITES ====="
grep -RInE 'request_execution_cancel(_from_database)?|confirm_execution_cancel(_from_database)?' \
  app tests \
  --include='*.py'

echo
echo "===== 4. BACKGROUND TASK AND SCHEDULER REFERENCES ====="
grep -RInE 'BackgroundTasks|add_task|asyncio.create_task|APScheduler|schedule|scheduler|lifespan' \
  app \
  --include='*.py'

echo
echo "===== 5. RECOVERY API TESTS ====="
grep -RInE 'recovery_actor|resolve_recovery|external_state_confirmed' \
  tests \
  --include='*.py'
