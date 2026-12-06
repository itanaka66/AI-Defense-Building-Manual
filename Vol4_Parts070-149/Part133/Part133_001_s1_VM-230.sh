# Run on: ai-defense-manager VM
# Run as: root
# Purpose: search for schema additions and migration of audit_logs.reason
# Changes: none

grep -R -n -E 'ALTER TABLE audit_logs|audit_logs.*reason|reason.*audit_logs' /var/tmp/ai-defense-manager-shadow/app /var/tmp/ai-defense-manager-shadow/tests
