# Run on: ai-defense-manager VM
# Run as: root
# Purpose: prevent writes during the production DB migration
# Changes: stops ai-defense-manager.service

systemctl stop ai-defense-manager
