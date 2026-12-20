# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 172 — Chapter 3: When Sending and Reconciliation Overlap
# Section: 3.4 Adding a Recovery Test
# Run on: VM 230
# Script 9 of chapter 3 in this part

cd /opt/ai-defense-manager && venv/bin/python -m unittest tests.test_firewall_authorization_transport.TestReconcileUnknownOutboxIntegration.test_send_success_commit_failure_recovers_without_resend -v
