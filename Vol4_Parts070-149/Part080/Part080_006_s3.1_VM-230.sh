cd /opt/ai-defense-manager || exit 1

echo "===== 1. RECOVERY STATE AND EXECUTION FUNCTIONS ====="
grep -nE '^def |recovery_required|timed_out|cancel_requested|cancelled|_audit' \
  app/services/execution_gateway.py

echo
echo "===== 2. AUDIT LOG IMPLEMENTATION ====="
grep -n -A35 -B8 '^def _audit' app/services/execution_gateway.py

echo
echo "===== 3. RECOVERY-RELATED TESTS ====="
grep -n -A12 -B5 -E 'recovery_required|timeout|cancel' \
  tests/test_execution_gateway.py

echo
echo "===== 4. EXECUTION DATABASE WRAPPERS ====="
sed -n '520,760p' app/services/execution_gateway.py

echo
echo "===== 5. AUDIT TABLE DEFINITION (SOURCE ONLY) ====="
grep -n -A24 -B5 'CREATE TABLE.*audit_logs' \
  app/services/analysis_history.py
