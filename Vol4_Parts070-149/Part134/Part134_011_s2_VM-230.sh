# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the change difference of analysis_history.py
# Changes: none

diff -u /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py.pre-fk-migration /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py
