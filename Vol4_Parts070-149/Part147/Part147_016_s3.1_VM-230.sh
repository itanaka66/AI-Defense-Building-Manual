# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check that the production backup exists and its size
# Changes: none (read-only)
ls -lt /var/backups/ai-defense-manager/daily/analysis_history.py.pre-audit-principal-*
