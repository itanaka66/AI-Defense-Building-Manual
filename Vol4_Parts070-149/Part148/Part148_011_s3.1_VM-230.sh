# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: back up the production AI analysis service before the change
# Changes: creates 1 backup file
cp -a /opt/ai-defense-manager/app/services/ai_analysis.py /var/backups/ai-defense-manager/daily/ai_analysis.py.pre-language-ja-20261201
