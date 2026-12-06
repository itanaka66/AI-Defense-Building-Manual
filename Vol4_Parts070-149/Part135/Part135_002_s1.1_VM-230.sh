# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the backup is identical and the end of the test file
# Changes: none

cmp -s /var/tmp/ai-defense-manager-shadow/tests/test_execution_api.py /var/tmp/ai-defense-manager-shadow/tests/test_execution_api.py.pre-db-error-test && echo "backup_match: yes" && tail -n 24 /var/tmp/ai-defense-manager-shadow/tests/test_execution_api.py
