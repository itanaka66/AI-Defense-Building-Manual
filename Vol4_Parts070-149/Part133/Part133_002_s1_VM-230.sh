# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the DB schema migration of audit_logs.reason
# Changes: none

sed -n '125,165p' /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py
