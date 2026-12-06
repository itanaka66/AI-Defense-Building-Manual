# Run on: ai-defense-manager VM
# Run as: root (tests run as ai-defense)
# Purpose: run the 6 dependency history API tests
# Changes: only a temporary test DB and temporary files

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest discover -s /var/tmp/ai-defense-manager-shadow/tests -p 'test_dependency_history_api.py' -v
