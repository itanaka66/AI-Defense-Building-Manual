# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the startup state of the production service
# Changes: none (status check only)
systemctl is-active ai-defense-manager
