# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the audit log INSERT code on the shadow side
# Changes: none (read-only)
sed -n '330,365p' /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py
