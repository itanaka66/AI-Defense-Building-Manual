# Run on: ai-defense-manager VM
# Run as: root
# Purpose: create a working copy of the approval tests for editing
# Changes: staging file in /var/tmp only

cp -a /opt/ai-defense-manager/tests/test_action_approval.py /var/tmp/test_action_approval.principal.py
