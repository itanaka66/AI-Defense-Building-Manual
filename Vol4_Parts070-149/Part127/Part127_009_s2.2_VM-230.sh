# Run on: ai-defense-manager VM
# Run as: root (test process as ai-defense)
# Purpose: run the 3 dependency monitoring service tests
# Changes: none

cd /var/tmp/ai-defense-manager-shadow || exit 1
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_dependency_monitor -v
