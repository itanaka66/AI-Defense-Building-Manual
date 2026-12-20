# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 24 — Chapter 5: Looking at the Running JVM
# Section: 5.2 jcmd
# Run on: security-core VM 220 (root)
# Script 4 of chapter 5 in this part

/usr/share/wazuh-indexer/jdk/bin/jcmd 1238 VM.classes | grep -Ei 'org\.opensearch\.security\.auditlog|SinkProvider|AuditMessageRouter'
