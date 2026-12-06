# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the difference of the approval service from production
# Changes: none

diff -u /opt/ai-defense-manager/app/services/action_approval.py /var/tmp/action_approval.production.py
