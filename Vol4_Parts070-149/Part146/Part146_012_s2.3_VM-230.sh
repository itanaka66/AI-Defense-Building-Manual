# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the INSERT code for analysis history and audit logs
# Changes: none (read-only)
sed -n '250,365p' /opt/ai-defense-manager/app/services/analysis_history.py
