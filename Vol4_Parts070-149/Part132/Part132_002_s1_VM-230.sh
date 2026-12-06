# Run on: ai-defense-manager VM
# Run as: root
# Purpose: list all API endpoint definitions and HTTP methods
# Changes: none

grep -n -E -e '@router\.' -e '^async def ' -e '^def ' /var/tmp/ai-defense-manager-shadow/app/api/*.py
