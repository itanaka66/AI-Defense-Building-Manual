# Run on: ai-defense-manager VM
# Run as: root
# Purpose: place the verification service verified in the shadow into production
# Changes: only 1 new file. DB and services unchanged

install -o root -g ai-defense /var/tmp/ai-defense-manager-shadow/app/services/execution_verification.py /opt/ai-defense-manager/app/services/execution_verification.py
