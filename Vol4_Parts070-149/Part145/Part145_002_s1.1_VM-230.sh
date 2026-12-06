# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the environment for running the DB backup
# Changes: none (read-only)

df -h /var/backups/ai-defense-manager /opt/ai-defense-manager/data && command -v sqlite3
