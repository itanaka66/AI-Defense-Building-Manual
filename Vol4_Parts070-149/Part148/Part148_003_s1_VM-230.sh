# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the existing AI analysis payload test
# Changes: none (read-only)
sed -n '1,240p' /var/tmp/ai-defense-manager-shadow/tests/test_ai_analysis_payload.py
