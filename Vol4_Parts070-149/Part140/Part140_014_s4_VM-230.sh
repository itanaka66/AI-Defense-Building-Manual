# Run on: ai-defense-manager VM
# Run as: root
# Purpose: apply the verified analysis_history.py for production
# Changes: replaces only production's analysis_history.py. DB and services unchanged

install -o root -g ai-defense -m 640 /var/tmp/analysis_history.production.py /opt/ai-defense-manager/app/services/analysis_history.py
