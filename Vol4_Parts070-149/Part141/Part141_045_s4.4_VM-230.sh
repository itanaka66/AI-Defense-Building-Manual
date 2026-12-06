# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the import and router registration positions in main.py
# Changes: none

sed -n '78,100p' /opt/ai-defense-manager/app/main.py && sed -n '118,136p' /opt/ai-defense-manager/app/main.py
