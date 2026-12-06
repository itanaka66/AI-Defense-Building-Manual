# Run on: ai-defense-manager VM
# Run as: root
# Purpose: place the execution verification API in production
# Changes: 1 new file, owner root:ai-defense, mode 640

install -o root -g ai-defense -m 640 /var/tmp/execution_verifications.production.py /opt/ai-defense-manager/app/api/execution_verifications.py
