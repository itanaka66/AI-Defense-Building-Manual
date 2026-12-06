# Run on: ai-defense-manager VM
# Run as: root
# Purpose: preserve the original Dependency History API test
# Changes: creates 1 backup file

cp -a /opt/ai-defense-manager/tests/test_dependency_history_api.py /opt/ai-defense-manager/tests/test_dependency_history_api.py.pre-principal
