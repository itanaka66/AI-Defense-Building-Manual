# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check whether the patch can be applied to the production file
# Changes: none (dry-run only)

patch --dry-run -p1 \
  -d /opt/ai-defense-manager \
  < /var/tmp/ai-defense-action-type.patch
