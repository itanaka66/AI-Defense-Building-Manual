# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 25 — Chapter 3: What Is Recorded
# Section: 3.5 The Names of the Setting Keys
# Run on: security-core VM 220 (root)
# Script 24 of chapter 3 in this part

/usr/share/wazuh-indexer/jdk/bin/javap -classpath '/usr/share/wazuh-indexer/plugins/opensearch-security/opensearch-security-2.19.6.0.jar:/usr/share/wazuh-indexer/lib/*' -p -c 'org.opensearch.security.auditlog.config.AuditConfig$Filter' | grep -n -A90 -B8 'from(org.opensearch.common.settings.Settings)'
