# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 128 — Chapter 3: Tests That Can Be Moved As Is
# Section: 3.3 SMTP Notification
# Run on: VM 230
# Script 6 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root (tests run as ai-defense)
# Purpose: check the 6 SMTP notification tests
# Changes: none

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python \
  -m unittest discover \
  -s /var/tmp/ai-defense-manager-shadow/tests \
  -t /var/tmp/ai-defense-manager-shadow \
  -p 'test_smtp_notification.py' -v
