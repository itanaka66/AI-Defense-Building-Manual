# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the change difference of the _audit helper
# Changes: none

diff -u /var/tmp/ai-defense-manager-shadow/app/services/execution_gateway.py.pre-audit-principal-write /var/tmp/ai-defense-manager-shadow/app/services/execution_gateway.py
