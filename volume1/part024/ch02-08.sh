# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 24 — Chapter 2: Reading the Security Plugin's Code
# Section: 2.4 The Code That Chooses the Output Destination (SinkProvider)
# Run on: security-core VM 220 (root)
# Script 8 of chapter 2 in this part

journalctl -u wazuh-indexer --since "2026-11-17 00:00:00" --no-pager -o cat | grep -Ei 'SinkProvider|sink .*created|Default endpoint could not be created|Audit logging unavailable|InternalOpenSearchSink|DebugSink|NoopSink'
