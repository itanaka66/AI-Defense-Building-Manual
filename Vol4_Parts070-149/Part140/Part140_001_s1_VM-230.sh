# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the difference between production and the verified shadow implementation
# Changes: none (read-only)

diff -u /opt/ai-defense-manager/app/services/execution_verification.py /var/tmp/ai-defense-manager-shadow/app/services/execution_verification.py
