# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 26 — Chapter 1: Where the Settings Are Read From
# Section: 1.3 ConfigurationRepository
# Run on: security-core VM 220 (root)
# Script 8 of chapter 1 in this part

/usr/share/wazuh-indexer/jdk/bin/javap -classpath '/usr/share/wazuh-indexer/plugins/opensearch-security/opensearch-security-2.19.6.0.jar:/usr/share/wazuh-indexer/lib/*' -p -c org.opensearch.security.configuration.ConfigurationRepository | grep -n -B 8 -A 12 -Ei 'AuditConfig|auditLog|auditLogImpl|setConfig|onChange'
