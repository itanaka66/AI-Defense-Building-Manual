# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 25 — Chapter 3: What Is Recorded
# Section: 3.3 Audit Categories
# Run on: security-core VM 220 (root)
# Script 7 of chapter 3 in this part

/usr/share/wazuh-indexer/jdk/bin/javap -classpath '/usr/share/wazuh-indexer/plugins/opensearch-security/opensearch-security-2.19.6.0.jar' -p -c org.opensearch.security.auditlog.impl.AuditLogImpl | grep -n -A 45 -E 'logFailedLogin|logSucceededLogin|logMissingPrivileges|logGrantedPrivileges|logIndexEvent|logSecurityIndexAttempt|logSSLException'
