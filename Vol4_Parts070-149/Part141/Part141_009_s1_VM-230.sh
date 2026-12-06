# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm exact match and permissions of the production placement
# Changes: none

cmp /opt/ai-defense-manager/app/api/recovery.py /var/tmp/recovery.production.py && stat -c '%U:%G %a %n' /opt/ai-defense-manager/app/api/recovery.py
