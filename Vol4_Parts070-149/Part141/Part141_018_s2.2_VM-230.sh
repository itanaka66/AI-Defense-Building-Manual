# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the difference of the approval API from production
# Changes: none

diff -u /opt/ai-defense-manager/app/api/approvals.py /var/tmp/approvals.production.py
