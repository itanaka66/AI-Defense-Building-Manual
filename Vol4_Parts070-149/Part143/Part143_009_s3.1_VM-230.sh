# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the difference in the Analysis History test fixture
# Changes: none

diff -u /opt/ai-defense-manager/tests/test_analysis_history_policy.py /var/tmp/ai-defense-manager-shadow/tests/test_analysis_history_policy.py
