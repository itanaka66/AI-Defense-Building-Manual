# Run on: ai-defense-manager VM
# Run as: root
# Purpose: preserve the production analysis history service before changing it
# Changes: creates 1 backup file. No change to production itself or the DB

cp -a /opt/ai-defense-manager/app/services/analysis_history.py /opt/ai-defense-manager/app/services/analysis_history.py.pre-shadow-rollout
