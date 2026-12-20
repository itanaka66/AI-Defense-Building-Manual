# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 26 — Chapter 1: Where the Settings Are Read From
# Section: 1.2 How AuditConfig Is Created
# Run on: security-core VM 220 (root)
# Script 6 of chapter 1 in this part

/usr/share/wazuh-indexer/jdk/bin/javap -classpath '/usr/share/wazuh-indexer/lib/*:/usr/share/wazuh-indexer/plugins/opensearch-security/*' -p -c org.opensearch.security.OpenSearchSecurityPlugin | grep -n -B 8 -A 12 'AuditLogImpl.setConfig\|setConfig:(Lorg/opensearch/security/auditlog/config/AuditConfig'
