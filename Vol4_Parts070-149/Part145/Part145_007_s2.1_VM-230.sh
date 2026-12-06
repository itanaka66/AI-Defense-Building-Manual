# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check all schema migrations included in the production DB initialization
# Changes: none (read-only)

sed -n '120,180p' /opt/ai-defense-manager/app/services/analysis_history.py && sed -n '65,115p' /opt/ai-defense-manager/app/services/execution_verification.py
