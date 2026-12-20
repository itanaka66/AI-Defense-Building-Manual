# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 25 — Chapter 2: How internal_opensearch Works
# Section: 2.2 When Saving Fails
# Run on: security-core VM 220 (root)
# Script 5 of chapter 2 in this part

grep -nEi 'rootLogger|logger\..*(auditlog|DebugSink)|appender|fileName|filePattern|console' /etc/wazuh-indexer/log4j2.properties
