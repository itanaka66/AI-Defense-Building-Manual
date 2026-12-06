# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify rollback on claim exceptions and rowcount mismatch
# Changes: test run only; production unchanged

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_outbox.TestNotificationOutboxClaim.test_claim_rolls_back_all_updates_when_one_update_fails \
  tests.test_notification_outbox.TestNotificationOutboxClaim.test_claim_rolls_back_when_update_rowcount_is_zero
