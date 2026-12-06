# Run on: ai-defense-manager VM
# Run as: root
# Purpose: apply the shadow execution gateway to production
# Changes: replaces only production's execution_gateway.py. DB and services unchanged

install -o root -g ai-defense -m 640 /var/tmp/ai-defense-manager-shadow/app/services/execution_gateway.py /opt/ai-defense-manager/app/services/execution_gateway.py
