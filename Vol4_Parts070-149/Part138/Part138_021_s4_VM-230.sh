# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the notification worker tests before fixing them
# Changes: creates 1 backup file in the shadow. The original file is not changed

test ! -e /var/tmp/ai-defense-manager-shadow/tests/test_notification_worker.py.pre-remove-duplicates && cp -a /var/tmp/ai-defense-manager-shadow/tests/test_notification_worker.py /var/tmp/ai-defense-manager-shadow/tests/test_notification_worker.py.pre-remove-duplicates && echo "Backup created"
