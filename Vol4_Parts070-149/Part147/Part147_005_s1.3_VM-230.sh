# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the definition of the audit_logs table
# Changes: none (read-only)
grep -n -A 22 -B 5 'CREATE TABLE.*audit_logs' /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py
