# Run on: ai-defense-manager VM
# Run as: root
# Purpose: preserve the shadow file before fixing it
# Changes: one backup file created in the shadow

cp -a /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py.pre-fk-migration
