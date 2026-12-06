# Run on: ai-defense-manager VM
# Run as: root
# Purpose: preserve the production execution gateway before changing it
# Changes: creates 1 backup file. No change to production itself or the DB

cp -a /opt/ai-defense-manager/app/services/execution_gateway.py /opt/ai-defense-manager/app/services/execution_gateway.py.pre-shadow-rollout
