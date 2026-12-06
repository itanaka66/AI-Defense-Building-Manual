# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the production analysis API
# Changes: creates 1 backup file

test ! -e /opt/ai-defense-manager/app/api/analysis.py.pre-shadow-rollout && cp -a /opt/ai-defense-manager/app/api/analysis.py /opt/ai-defense-manager/app/api/analysis.py.pre-shadow-rollout && echo "Backup created"
