# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 115 — Chapter 4: The State of the Shadow API
# Section: 4.2 Checking with TestClient
# Run on: VM 230
# Script 4 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm the authenticated 200 response of the dry-run API through the tests
# Changes: none (tests using the existing isolated DB only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_dry_run_api.TestDryRunAPI.test_approved_proposal_returns_simulation_only \
  -v
