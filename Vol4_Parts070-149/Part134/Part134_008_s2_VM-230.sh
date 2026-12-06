# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the range of the initialize_database function to replace
# Changes: none

sed -n '128,174p' /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py
