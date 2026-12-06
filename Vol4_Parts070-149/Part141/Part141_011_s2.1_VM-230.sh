# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the function definitions of the approval service
# Changes: none

grep -n -A 18 '^def decide_action' /opt/ai-defense-manager/app/services/action_approval.py
