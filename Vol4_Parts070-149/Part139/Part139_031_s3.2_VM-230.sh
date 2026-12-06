# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the differences in the 2 fixed files
# Changes: none (read-only)

diff -u /var/tmp/ai-defense-manager-shadow/app/services/execution_verification.py.pre-legacy-migration-fix /var/tmp/ai-defense-manager-shadow/app/services/execution_verification.py
