# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the verification tests before fixing them
# Changes: creates 1 backup file in the shadow. No effect on production

test ! -e /var/tmp/ai-defense-manager-shadow/tests/test_execution_verification_service.py.pre-legacy-migration-test && cp -a /var/tmp/ai-defense-manager-shadow/tests/test_execution_verification_service.py /var/tmp/ai-defense-manager-shadow/tests/test_execution_verification_service.py.pre-legacy-migration-test && echo "Backup created"
