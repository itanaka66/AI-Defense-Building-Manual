# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 24 — Chapter 4: How Events Are Distributed
# Section: 4.3 Messages at Startup
# Run on: security-core VM 220 (root)
# Script 6 of chapter 4 in this part

journalctl -u wazuh-indexer --since "2026-11-17 00:00:00" --no-pager -o cat | grep -Ei 'Message routing enabled|No default storage available|Default endpoint could not be created|audit log may not work properly|message router is disabled'
