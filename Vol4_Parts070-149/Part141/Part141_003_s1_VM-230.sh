# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the production recovery API
# Changes: creates 1 backup file

test ! -e /opt/ai-defense-manager/app/api/recovery.py.pre-shadow-rollout && cp -a /opt/ai-defense-manager/app/api/recovery.py /opt/ai-defense-manager/app/api/recovery.py.pre-shadow-rollout && echo "Backup created"
