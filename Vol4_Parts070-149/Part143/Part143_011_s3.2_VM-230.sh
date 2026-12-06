# Run on: ai-defense-manager VM
# Run as: root
# Purpose: preserve the original Analysis History test
# Changes: creates a new backup file

cp -a /opt/ai-defense-manager/tests/test_analysis_history_policy.py /opt/ai-defense-manager/tests/test_analysis_history_policy.py.pre-principal
