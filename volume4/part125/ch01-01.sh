# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 125 — Chapter 1: Tests for the Worker and the CLI
# Section: 1.1 The Worker's Basic Paths
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: preserve the state before adding notification_worker tests
# Changes: only a backup file created; shadow source unchanged

cd /var/tmp/ai-defense-manager-shadow || exit 1

if [ -e tests/test_notification_worker.py ]; then
  echo "STOP: test_notification_worker.py already exists"
  exit 1
fi

cp -a app/services/notification_worker.py \
  /var/tmp/notification_worker.py.before_tests

sha256sum \
  app/services/notification_worker.py \
  /var/tmp/notification_worker.py.before_tests
