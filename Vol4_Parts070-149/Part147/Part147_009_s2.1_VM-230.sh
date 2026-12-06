# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: recheck the shadow audit log INSERT to be fixed
# Changes: none (read-only)
sed -n '340,360p' /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py
