# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 250 — Chapter 1: Expired Claims
# Run on: VM 230
# Script 4 of chapter 1 in this part

cd /opt/ai-defense-manager && venv/bin/python -m unittest tests.test_firewall_inspect_worker.TestInspectClaimWorker.test_expired_old_claim_does_not_starve_later_valid_claim -v
