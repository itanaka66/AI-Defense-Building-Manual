# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check principal_id support in the analysis API
# Changes: none

diff -u /opt/ai-defense-manager/app/api/analysis.py /var/tmp/ai-defense-manager-shadow/app/api/analysis.py
