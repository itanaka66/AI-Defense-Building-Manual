# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 126 — Chapter 1: Restoring the Production Tests
# Section: 1.2 Fixing the Worker Tests
# Run on: VM 230
# Script 3 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run the 13 restored worker tests
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python \
  -m unittest tests.test_notification_worker -v
