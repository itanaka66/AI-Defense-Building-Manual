# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the principal_id difference in decide_action
# Changes: none

diff -u /opt/ai-defense-manager/app/services/action_approval.py /var/tmp/ai-defense-manager-shadow/app/services/action_approval.py
