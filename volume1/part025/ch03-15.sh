# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 25 — Chapter 3: What Is Recorded
# Section: 3.4 The Scope of Document Read/Write Auditing (Compliance)
# Run on: security-core VM 220 (root)
# Script 15 of chapter 3 in this part

/usr/share/wazuh-indexer/jdk/bin/javap -classpath '/usr/share/wazuh-indexer/lib/*:/usr/share/wazuh-indexer/plugins/opensearch-security/*' -p -c org.opensearch.security.compliance.ComplianceConfig | grep -n -B 5 -A 14 -E 'writeHistoryEnabledForIndex|readHistoryEnabledForIndex|write_watched_indices|read_watched_fields'
