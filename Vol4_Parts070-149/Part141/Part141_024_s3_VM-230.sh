# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the difference of the analysis API from production
# Changes: none

diff -u /opt/ai-defense-manager/app/api/analysis.py /var/tmp/analysis.production.py
