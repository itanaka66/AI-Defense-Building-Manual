# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check DB initialization and the audit_logs definition in the execution API tests
# Changes: none

grep -n -A 18 -B 5 'CREATE TABLE audit_logs' /var/tmp/ai-defense-manager-shadow/tests/test_execution_api.py
