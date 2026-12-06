# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the expected diff after applying the patch
# Changes: none (not applied; diff display only)

patch --dry-run --verbose -p1 \
  -d /opt/ai-defense-manager \
  < /var/tmp/ai-defense-action-type.patch
