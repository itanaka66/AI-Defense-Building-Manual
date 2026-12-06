# Run on: ai-defense-manager VM
# Run as: root (test process as ai-defense)
# Purpose: regression check of the analysis history policy and principal identification
# Changes: none

cd /var/tmp/ai-defense-manager-shadow || exit 1
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_analysis_history_policy \
  tests.test_analysis_identity_api -v
