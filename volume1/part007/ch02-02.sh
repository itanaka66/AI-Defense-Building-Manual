# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 2: Checking Ingestion After Deployment
# Section: 2.2 Ingesting New Alerts
# Run on: security-core VM 220 (root)
# Script 2 of chapter 2 in this part

journalctl -u wazuh-collector \
  --since "2026-11-18 21:53:13" \
  --no-pager
