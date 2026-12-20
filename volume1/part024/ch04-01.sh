# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 24 — Chapter 4: How Events Are Distributed
# Section: 4.1 The Audit Classes
# Run on: security-core VM 220 (root)
# Script 1 of chapter 4 in this part

/usr/share/wazuh-indexer/jdk/bin/jar tf /usr/share/wazuh-indexer/plugins/opensearch-security/opensearch-security-2.19.6.0.jar | grep -Ei 'audit.*(logger|log|sink)|Audit.*(Logger|Log|Sink)|AuditLog'
