# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the service status right before the production migration
# Changes: none (read-only)

systemctl status ai-defense-manager --no-pager
