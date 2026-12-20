# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 149 — Chapter 2: Wazuh Integration and Dependency Monitoring
# Section: 2.2 Dependency Monitoring and the Notification Worker
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check periodic execution of dependency monitoring and the notification worker
# Changes: none (timer list only)
systemctl list-timers --all | grep -Ei 'dependency|notification'
