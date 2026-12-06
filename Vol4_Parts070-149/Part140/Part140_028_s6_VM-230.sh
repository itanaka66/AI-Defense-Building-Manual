# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the production API authentication module
# Changes: creates 1 backup file

test ! -e /opt/ai-defense-manager/app/core/api_auth.py.pre-shadow-rollout && cp -a /opt/ai-defense-manager/app/core/api_auth.py /opt/ai-defense-manager/app/core/api_auth.py.pre-shadow-rollout && echo "Backup created"
