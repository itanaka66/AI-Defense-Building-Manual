# Run on: ai-defense-manager VM
# Run as: root
# Purpose: search all shadow tests for DB initialization and audit log migration tests
# Changes: none

grep -R -n -E 'initialize_database|ALTER TABLE audit_logs ADD COLUMN reason|PRAGMA table_info\(audit_logs\)' /var/tmp/ai-defense-manager-shadow/tests --include='*.py'
