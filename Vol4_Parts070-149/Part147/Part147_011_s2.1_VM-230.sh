# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the audit log INSERT after the fix
# Changes: none (read-only)
sed -n '340,360p' /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py
