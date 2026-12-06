# Run on: ai-defense-manager VM
# Run as: root
# Purpose: stage the shadow approval service
# Changes: creates 1 file in /var/tmp

cp /var/tmp/ai-defense-manager-shadow/app/services/action_approval.py /var/tmp/action_approval.production.py
