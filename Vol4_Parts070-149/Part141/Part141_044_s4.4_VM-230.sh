# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the main.py difference between production and the shadow
# Changes: none

diff -u /opt/ai-defense-manager/app/main.py /var/tmp/ai-defense-manager-shadow/app/main.py
