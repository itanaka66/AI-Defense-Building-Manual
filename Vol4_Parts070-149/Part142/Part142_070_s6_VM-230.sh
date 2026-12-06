# Run on: ai-defense-manager VM
# Run as: root
# Purpose: identify the shadow recovery-related tests
# Changes: none

find /var/tmp/ai-defense-manager-shadow/tests -maxdepth 1 -type f -iname '*recover*' -printf '%f\n'
