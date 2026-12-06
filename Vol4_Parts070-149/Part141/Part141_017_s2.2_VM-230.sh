# Run on: ai-defense-manager VM
# Run as: root
# Purpose: stage the shadow approval API
# Changes: creates 1 file in /var/tmp

cp /var/tmp/ai-defense-manager-shadow/app/api/approvals.py /var/tmp/approvals.production.py
