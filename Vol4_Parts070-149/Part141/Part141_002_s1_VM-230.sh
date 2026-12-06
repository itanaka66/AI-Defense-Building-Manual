# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the difference of the recovery API between production and the shadow
# Changes: none (read-only)

diff -u /opt/ai-defense-manager/app/api/recovery.py /var/tmp/ai-defense-manager-shadow/app/api/recovery.py
