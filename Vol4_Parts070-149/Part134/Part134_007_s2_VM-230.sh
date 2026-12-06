# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm the shadow backup is identical to the original file
# Changes: none

sha256sum /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py.pre-fk-migration
