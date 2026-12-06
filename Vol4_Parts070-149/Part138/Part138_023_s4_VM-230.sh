# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: check that the notification worker tests run
# Changes: none (test run only. Effects on the shadow DB and the like are limited to the test code)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -p "test_notification_worker.py" -v'
