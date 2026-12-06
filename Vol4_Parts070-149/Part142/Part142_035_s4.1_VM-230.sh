# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up before updating the approval tests
# Changes: creates 1 backup file

test ! -e /opt/ai-defense-manager/tests/test_action_approval.py.pre-principal && cp -a /opt/ai-defense-manager/tests/test_action_approval.py /opt/ai-defense-manager/tests/test_action_approval.py.pre-principal && echo "Backup created"
