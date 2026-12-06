# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check that the production service is running
# Changes: none (status check only)
systemctl is-active ai-defense-manager
