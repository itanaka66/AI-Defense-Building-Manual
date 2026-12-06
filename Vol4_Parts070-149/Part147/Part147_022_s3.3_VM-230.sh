# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check where the test DB schema is initialized
# Changes: none (read-only)
grep -n -A 35 -B 10 'class TestAnalysisHistoryPolicy' /opt/ai-defense-manager/tests/test_analysis_history_policy.py
