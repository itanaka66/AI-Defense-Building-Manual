# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 29 — Chapter 2: Rewriting the Read Position
# Section: 2.5 Is It Reading Forward?
# Run on: VM 220
# Script 10 of chapter 2 in this part

systemctl is-active wazuh-collector.service
journalctl -u wazuh-collector.service --since "2026-11-21 10:45:00" --no-pager -o cat | grep -E 'ERROR|WARNING|Duplicate alert skipped|PostgreSQL connection|Resuming current alert'
