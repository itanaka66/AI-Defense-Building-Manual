# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the production approval API
# Changes: creates 1 backup file

test ! -e /opt/ai-defense-manager/app/api/approvals.py.pre-shadow-rollout && cp -a /opt/ai-defense-manager/app/api/approvals.py /opt/ai-defense-manager/app/api/approvals.py.pre-shadow-rollout && echo "Backup created"
