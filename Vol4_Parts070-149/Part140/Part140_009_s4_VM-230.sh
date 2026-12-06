# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check production DB connection settings and initialization
# Changes: none (read-only)

sed -n '1,145p' /opt/ai-defense-manager/app/services/analysis_history.py
