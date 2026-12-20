# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 250 — Chapter 2: Already-Attempted Claims
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager && venv/bin/python -m unittest tests.test_firewall_inspect_worker.TestInspectClaimWorker.test_existing_attempt_does_not_starve_later_valid_claim -v
