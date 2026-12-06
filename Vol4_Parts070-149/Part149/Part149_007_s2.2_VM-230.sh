# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check periodic execution of dependency monitoring and the notification worker
# Changes: none (timer list only)
systemctl list-timers --all | grep -Ei 'dependency|notification'
