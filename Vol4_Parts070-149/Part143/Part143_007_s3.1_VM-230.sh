# Run on: ai-defense-manager VM
# Run as: root
# Purpose: compare the test items of the shadow and production versions of the two related tests
# Changes: none

grep -n '^    def test_' /opt/ai-defense-manager/tests/test_analysis_history_policy.py /var/tmp/ai-defense-manager-shadow/tests/test_analysis_history_policy.py /opt/ai-defense-manager/tests/test_dependency_history_api.py /var/tmp/ai-defense-manager-shadow/tests/test_dependency_history_api.py
