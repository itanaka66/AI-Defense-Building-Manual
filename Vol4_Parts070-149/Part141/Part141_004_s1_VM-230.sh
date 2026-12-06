# Run on: ai-defense-manager VM
# Run as: root
# Purpose: stage the shadow recovery API
# Changes: creates 1 file in /var/tmp

cp /var/tmp/ai-defense-manager-shadow/app/api/recovery.py /var/tmp/recovery.production.py
