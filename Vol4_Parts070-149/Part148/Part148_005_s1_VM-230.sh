# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the current implementation of the shadow AI analysis service
# Changes: none (read-only)
sed -n '1,155p' /var/tmp/ai-defense-manager-shadow/app/services/ai_analysis.py
