# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the arguments of save_analysis and how the principal ID is passed
# Changes: none (read-only)
grep -n -A 18 -B 5 'def save_analysis' /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py
