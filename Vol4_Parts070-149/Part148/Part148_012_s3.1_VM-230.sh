# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: verify the production backup before the change
# Changes: none (read-only)
stat -c '%n | %s bytes | %U:%G | %a' /var/backups/ai-defense-manager/daily/ai_analysis.py.pre-language-ja-20261201
