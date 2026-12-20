# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 24 — Chapter 4: How Events Are Distributed
# Section: 4.2 The Router
# Run on: security-core VM 220 (root)
# Script 5 of chapter 4 in this part

/usr/share/wazuh-indexer/jdk/bin/javap -classpath '/usr/share/wazuh-indexer/lib/*:/usr/share/wazuh-indexer/plugins/opensearch-security/*' -p -c org.opensearch.security.auditlog.impl.AuditLogImpl | sed -n '1,110p'
