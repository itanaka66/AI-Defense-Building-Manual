# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 24 — Chapter 4: How Events Are Distributed
# Section: 4.3 Messages at Startup
# Run on: security-core VM 220 (root)
# Script 7 of chapter 4 in this part

grep -RniE 'Message routing enabled|No default storage available|Default endpoint could not be created|message router is disabled|audit log may not work properly' /var/log/wazuh-indexer/ 2>/dev/null
