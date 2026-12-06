# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: locate the code that records the analysis_created audit log
# Changes: none (read-only)
grep -R -n --include='*.py' -E 'analysis_created|actor_principal_id|write_audit|audit_logs' /opt/ai-defense-manager/app
