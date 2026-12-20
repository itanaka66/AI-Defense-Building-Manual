# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 226 — Chapter 2: Running the Tests
# Run on: VM 230
# Script 1 of chapter 2 in this part

sed -i 's/with self.assertRaises(sqlite3.IntegrityError):/with self.assertRaises(ExecutionConflictError):/' /opt/ai-defense-manager/tests/test_execution_verification_service.py
