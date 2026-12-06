# Run on: ai-defense-manager VM
# Run as: root
# Purpose: inventory of authentication dependencies across all API routers
# Changes: none

grep -n -E -e 'require_identity' -e 'require_scope' -e 'require_verifier' -e 'Depends' /var/tmp/ai-defense-manager-shadow/app/api/*.py
