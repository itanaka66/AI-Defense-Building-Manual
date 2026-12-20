# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 24 — Chapter 2: Reading the Security Plugin's Code
# Section: 2.5 The Setting's Default Value
# Run on: security-core VM 220 (root)
# Script 12 of chapter 2 in this part

/usr/share/wazuh-indexer/jdk/bin/javap -classpath '/usr/share/wazuh-indexer/lib/*:/usr/share/wazuh-indexer/plugins/opensearch-security/*' -p -c org.opensearch.security.auditlog.sink.SinkProvider | grep -n -B 12 -A 18 -E 'DebugSink|NoopSink|createSink|Default endpoint could not be created|Audit logging unavailable'
