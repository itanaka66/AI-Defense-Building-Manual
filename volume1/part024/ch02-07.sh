# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 24 — Chapter 2: Reading the Security Plugin's Code
# Section: 2.4 The Code That Chooses the Output Destination (SinkProvider)
# Run on: security-core VM 220 (root)
# Script 7 of chapter 2 in this part

 /usr/share/wazuh-indexer/jdk/bin/javap -classpath /usr/share/wazuh-indexer/plugins/opensearch-security/opensearch-security-2.19.6.0.jar -p -c org.opensearch.security.auditlog.sink.SinkProvider
