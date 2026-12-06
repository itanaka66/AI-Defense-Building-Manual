# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run all notification worker tests and all shadow tests
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

echo "===== Notification Worker tests ====="
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_worker -v || exit 1

echo
echo "===== Full Shadow test suite ====="
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v
