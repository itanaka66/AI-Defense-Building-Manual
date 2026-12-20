# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 24 — Chapter 5: Looking at the Running JVM
# Section: 5.3 JVM and Startup Settings
# Run on: security-core VM 220 (root)
# Script 5 of chapter 5 in this part

/usr/share/wazuh-indexer/jdk/bin/jcmd 1238 VM.class_hierarchy org.opensearch.security.auditlog.impl.AuditLogImpl
