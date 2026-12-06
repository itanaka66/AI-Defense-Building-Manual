# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the number of differing files under app between production and the shadow
# Changes: none (read-only)

diff -qr /opt/ai-defense-manager/app /var/tmp/ai-defense-manager-shadow/app | wc -l
