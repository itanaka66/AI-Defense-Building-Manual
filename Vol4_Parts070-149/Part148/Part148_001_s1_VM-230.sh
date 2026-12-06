# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the AI analysis prompt and the language-setting handling
# Changes: none (read-only)
grep -n -A 55 -B 8 'SYSTEM_PROMPT\|requested_language\|language' /opt/ai-defense-manager/app/services/ai_analysis.py
