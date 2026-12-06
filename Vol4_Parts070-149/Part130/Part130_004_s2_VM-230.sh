# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check differences of the whole app directory between production and the shadow
# Changes: none (read-only)

diff -qr /opt/ai-defense-manager/app /var/tmp/ai-defense-manager-shadow/app
