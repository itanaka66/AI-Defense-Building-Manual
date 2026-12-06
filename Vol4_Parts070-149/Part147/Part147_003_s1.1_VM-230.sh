# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the rest of the shadow test file
# Changes: none (read-only)
sed -n '150,300p' /var/tmp/ai-defense-manager-shadow/tests/test_analysis_history_policy.py
