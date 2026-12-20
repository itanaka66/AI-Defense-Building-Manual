# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 8: Deploying to Production and a Startup Problem
# Section: 8.5 Restarting, and the Startup Failure
# Run on: security-core VM 220 (root)
# Script 11 of chapter 8 in this part

journalctl -u wazuh-collector \
  --since "2026-11-18 15:14:00" \
  --no-pager -o cat
