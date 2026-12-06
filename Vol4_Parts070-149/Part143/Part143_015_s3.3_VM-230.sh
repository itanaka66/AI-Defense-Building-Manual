# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the scope of changes in the temporary file
# Changes: none

diff -u /var/tmp/ai-defense-manager-shadow/tests/test_analysis_history_policy.py /var/tmp/test_analysis_history_policy.production.py
