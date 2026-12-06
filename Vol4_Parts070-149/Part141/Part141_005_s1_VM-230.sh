# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm the staging copy matches
# Changes: none

cmp /var/tmp/recovery.production.py /var/tmp/ai-defense-manager-shadow/app/api/recovery.py && echo "Staging copy verified"
