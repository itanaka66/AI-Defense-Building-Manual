# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 1: Checking the Current Design
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== OUTBOX SCHEMA / INITIALIZATION ====="
grep -nE '^(SCHEMA|def |class )|CREATE TABLE|CREATE INDEX|initialize|executescript' \
  app/services/notification_outbox.py

echo
echo "===== DEPENDENCY HISTORY INTEGRATION ====="
grep -nE 'def record_dependency_check|enqueue_notifications|enqueue_dependency_transition|commit|rollback' \
  app/services/dependency_history.py

echo
echo "===== DEPENDENCY MONITOR CALL SITES ====="
grep -RInE 'record_dependency_check|enqueue_notifications' \
  app/services app/cli --include='*.py' | head -35

echo
echo "===== WORKER ENTRY POINT ====="
grep -nE '^def |^class |smtp_enabled|claim_due_notifications|send_notification|mark_notification' \
  app/services/notification_worker.py app/cli/notification_worker.py

echo
echo "===== DATABASE INITIALIZATION REFERENCES ====="
grep -RInE 'notification_outbox|initialize_database|initialize.*schema' \
  app --include='*.py' | head -35
