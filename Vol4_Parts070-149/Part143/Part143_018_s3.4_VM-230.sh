# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the backup destination for the Dependency History API test
# Changes: none

test ! -e /opt/ai-defense-manager/tests/test_dependency_history_api.py.pre-principal && echo "Backup path is available"
