# Run on: ai-defense-manager VM
# Run as: root
# Purpose: final check of the difference to apply to production
# Changes: none (read-only)

diff -u /opt/ai-defense-manager/app/services/analysis_history.py /var/tmp/analysis_history.production.py
