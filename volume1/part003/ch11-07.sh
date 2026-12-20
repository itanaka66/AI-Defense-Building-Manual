# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 11: Checking Operation with Real Alerts
# Section: 11.4 Generating a Real Alert
# Run on: the Proxmox host (root@pve)
# Script 7 of chapter 11 in this part

pct exec 109 -- bash -c '
printf "%s\n" \
  "{\"timestamp\":\"2026-11-18 20:01:00 JST\",\"event\":\"POSTGRESQL_WARNING\"}" \
  >> /var/log/postgresql-wazuh/events.log
'
