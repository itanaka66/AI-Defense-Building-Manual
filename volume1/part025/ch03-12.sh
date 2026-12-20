# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 25 — Chapter 3: What Is Recorded
# Section: 3.4 The Scope of Document Read/Write Auditing (Compliance)
# Run on: security-core VM 220 (root)
# Script 12 of chapter 3 in this part

/usr/share/wazuh-indexer/jdk/bin/javap -classpath '/usr/share/wazuh-indexer/plugins/opensearch-security/opensearch-security-2.19.6.0.jar' -p -c -verbose org.opensearch.security.auditlog.impl.AbstractAuditLog | grep -n -B 12 -A 18 'COMPLIANCE_INTERNAL_CONFIG_WRITE'
