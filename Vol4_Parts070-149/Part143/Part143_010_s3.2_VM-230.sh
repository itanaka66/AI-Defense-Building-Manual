# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check for an existing backup of the Analysis History test
# Changes: none

stat -c '%U:%G %a %n' /opt/ai-defense-manager/tests/test_analysis_history_policy.py.pre-principal
