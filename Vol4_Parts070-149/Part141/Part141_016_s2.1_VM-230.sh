# Run on: ai-defense-manager VM
# Run as: root
# Purpose: apply the approval service to production
# Changes: replaces action_approval.py (root:ai-defense, 640)

install -o root -g ai-defense -m 640 /var/tmp/action_approval.production.py /opt/ai-defense-manager/app/services/action_approval.py
