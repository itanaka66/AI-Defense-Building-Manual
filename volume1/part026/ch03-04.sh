# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 26 — Chapter 3: Changing It Through the Audit API
# Section: 3.1 Checking How to Change It
# Run on: security-core VM 220 (root)
# Script 4 of chapter 3 in this part

/usr/share/wazuh-indexer/jdk/bin/javap -classpath '/usr/share/wazuh-indexer/plugins/opensearch-security/opensearch-security-2.19.6.0.jar:/usr/share/wazuh-indexer/lib/*' -p -c org.opensearch.security.dlic.rest.api.AbstractApiAction | grep -A100 -B10 -E 'processPatchRequest|processPutRequest|processChangeRequest'
