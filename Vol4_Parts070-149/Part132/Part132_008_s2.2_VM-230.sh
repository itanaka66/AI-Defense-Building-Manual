# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check RequestBodyLimitMiddleware's limit check and rejection response
# Changes: none

sed -n '1,90p' /var/tmp/ai-defense-manager-shadow/app/main.py
