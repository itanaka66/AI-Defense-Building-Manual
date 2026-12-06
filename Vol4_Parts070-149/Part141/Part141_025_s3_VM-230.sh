# Run on: ai-defense-manager VM
# Run as: root
# Purpose: apply the analysis API to production
# Changes: replaces analysis.py (root:ai-defense, 640)

install -o root -g ai-defense -m 640 /var/tmp/analysis.production.py /opt/ai-defense-manager/app/api/analysis.py
