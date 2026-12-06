# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm the pre-fix source matches the backup
# Changes: none (read-only)

sha256sum /var/tmp/ai-defense-manager-shadow/app/services/execution_verification.py /var/tmp/ai-defense-manager-shadow/app/services/execution_verification.py.pre-legacy-migration-fix
