# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the changes to the approval API
# Changes: none

diff -u /opt/ai-defense-manager/app/api/approvals.py /var/tmp/ai-defense-manager-shadow/app/api/approvals.py
