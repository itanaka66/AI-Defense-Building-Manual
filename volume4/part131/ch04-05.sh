# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 4: Fixing Dependency Monitoring Too
# Run on: VM 230
# Script 5 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the dependency_monitor.py difference between production and the shadow in detail
# Changes: none

diff -u /opt/ai-defense-manager/app/services/dependency_monitor.py /var/tmp/ai-defense-manager-shadow/app/services/dependency_monitor.py
