# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 24 — Chapter 3: Is It Set Through Another Path?
# Section: 3.4 When the Output Destination Is null
# Run on: security-core VM 220 (root)
# Script 8 of chapter 3 in this part

journalctl -u wazuh-indexer --since "2026-11-17 00:00:00" --no-pager -o cat | grep -Ei 'AuditLog|AuditLogger|AuditLogSink|SinkProvider|auditlog|audit logger|audit logging'
