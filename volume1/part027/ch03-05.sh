# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 27 — Chapter 3: Is the Design One in Which the Settings Persist?
# Section: 3.3 Loading at Startup
# Run on: security-core VM 220 (root)
# Script 5 of chapter 3 in this part

/usr/share/wazuh-indexer/jdk/bin/javap -classpath '/usr/share/wazuh-indexer/plugins/opensearch-security/opensearch-security-2.19.6.0.jar:/usr/share/wazuh-indexer/lib/*' -p -c 'org.opensearch.security.configuration.ConfigurationLoaderSecurity7$1' | grep -n -A35 -B15 -E 'AUDIT|isAuditConfigDocPresentInIndex|AtomicBoolean|set:|noData|success'
