# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: back up the production file to be fixed
# Changes: creates a new backup file only
cp -a /opt/ai-defense-manager/app/services/analysis_history.py /var/backups/ai-defense-manager/daily/analysis_history.py.pre-audit-principal-$(date +%Y%m%dT%H%M%S)
