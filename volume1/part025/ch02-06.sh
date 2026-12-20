# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 25 — Chapter 2: How internal_opensearch Works
# Section: 2.3 How the Spare Output Destination Is Chosen
# Run on: security-core VM 220 (root)
# Script 6 of chapter 2 in this part

/usr/share/wazuh-indexer/jdk/bin/javap -classpath '/usr/share/wazuh-indexer/plugins/opensearch-security/opensearch-security-2.19.6.0.jar' -p -c org.opensearch.security.auditlog.sink.SinkProvider | grep -n -B 8 -A 15 -E 'FALLBACKSINK_NAME|fallback|DebugSink|createSink'
