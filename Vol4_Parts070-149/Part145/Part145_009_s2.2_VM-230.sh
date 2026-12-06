# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm the service has stopped and no process is using the DB
# Changes: none (read-only)

systemctl is-active ai-defense-manager; pgrep -a -f '[u]vicorn'
