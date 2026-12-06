# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the RequestBodyLimitMiddleware implementation with line numbers
# Changes: none

nl -ba /var/tmp/ai-defense-manager-shadow/app/main.py | sed -n '1,115p'
