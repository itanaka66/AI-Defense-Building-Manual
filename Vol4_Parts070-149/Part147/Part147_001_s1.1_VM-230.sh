# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the structure of the shadow analysis history test
# Changes: none (read-only)
sed -n '1,180p' /var/tmp/ai-defense-manager-shadow/tests/test_analysis_history_policy.py
