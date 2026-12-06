# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the production approval service
# Changes: creates 1 backup file

test ! -e /opt/ai-defense-manager/app/services/action_approval.py.pre-shadow-rollout && cp -a /opt/ai-defense-manager/app/services/action_approval.py /opt/ai-defense-manager/app/services/action_approval.py.pre-shadow-rollout && echo "Backup created"
