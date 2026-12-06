# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the latest run results of dependency monitoring and the notification worker
# Changes: none (status only)
systemctl status ai-defense-dependency-monitor.service ai-defense-notification-worker.service --no-pager
