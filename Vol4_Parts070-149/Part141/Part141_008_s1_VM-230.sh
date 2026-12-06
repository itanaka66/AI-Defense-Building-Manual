# Run on: ai-defense-manager VM
# Run as: root
# Purpose: apply the recovery API to production
# Changes: replaces recovery.py (root:ai-defense, 640)

install -o root -g ai-defense -m 640 /var/tmp/recovery.production.py /opt/ai-defense-manager/app/api/recovery.py
