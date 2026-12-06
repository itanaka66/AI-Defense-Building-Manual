# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run the 13 restored worker tests
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python \
  -m unittest tests.test_notification_worker -v
