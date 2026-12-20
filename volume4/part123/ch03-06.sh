# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 123 — Chapter 3: Recovery and Expiry
# Section: 3.2 expire_stale_executions()
# Run on: VM 230
# Script 6 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: regression tests of the whole shadow
# Changes: none (test run only; production not touched)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests \
  -v
