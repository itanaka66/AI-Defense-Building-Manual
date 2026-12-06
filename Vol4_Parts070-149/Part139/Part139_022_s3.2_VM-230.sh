# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the execution verification source before fixing it
# Changes: creates 1 backup file in the shadow. No effect on production

test ! -e /var/tmp/ai-defense-manager-shadow/app/services/execution_verification.py.pre-legacy-migration-fix && cp -a /var/tmp/ai-defense-manager-shadow/app/services/execution_verification.py /var/tmp/ai-defense-manager-shadow/app/services/execution_verification.py.pre-legacy-migration-fix && echo "Backup created"
