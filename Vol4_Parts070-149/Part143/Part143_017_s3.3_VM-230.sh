# Run on: ai-defense-manager VM
# Run as: root
# Purpose: apply the verified Analysis History test
# Changes: test file only. The original backup is kept

install -o root -g root -m 644 /var/tmp/test_analysis_history_policy_production.py /opt/ai-defense-manager/tests/test_analysis_history_policy.py
