# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the production audit log schema and principal_id migration
# Changes: none

grep -n -C 4 -E 'actor_principal_id|CREATE TABLE IF NOT EXISTS audit_logs|ALTER TABLE audit_logs' /opt/ai-defense-manager/app/services/analysis_history.py
