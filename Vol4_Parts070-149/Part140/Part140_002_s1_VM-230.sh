# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the production service file layout and destination
# Changes: none (read-only)

ls -ld /opt/ai-defense-manager/app/services && ls -la /opt/ai-defense-manager/app/services
