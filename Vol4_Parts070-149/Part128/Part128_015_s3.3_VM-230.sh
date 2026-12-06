# Run on: ai-defense-manager VM
# Run as: root (tests run as ai-defense)
# Purpose: check the 6 SMTP notification tests
# Changes: none

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python \
  -m unittest discover \
  -s /var/tmp/ai-defense-manager-shadow/tests \
  -t /var/tmp/ai-defense-manager-shadow \
  -p 'test_smtp_notification.py' -v
