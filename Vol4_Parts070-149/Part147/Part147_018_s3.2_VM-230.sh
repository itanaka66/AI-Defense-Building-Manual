# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the fix to the production audit log INSERT
# Changes: none (read-only)
sed -n '340,360p' /opt/ai-defense-manager/app/services/analysis_history.py
