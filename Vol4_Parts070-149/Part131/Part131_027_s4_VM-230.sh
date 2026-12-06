# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the dependency_monitor.py difference between production and the shadow in detail
# Changes: none

diff -u /opt/ai-defense-manager/app/services/dependency_monitor.py /var/tmp/ai-defense-manager-shadow/app/services/dependency_monitor.py
