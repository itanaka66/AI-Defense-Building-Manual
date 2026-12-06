# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up main.py before changing it
# Changes: creates 1 backup file

cp -a /opt/ai-defense-manager/app/main.py /opt/ai-defense-manager/app/main.py.pre-execution-verifications
