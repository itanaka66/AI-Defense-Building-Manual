# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 2: Preparing the Definition Files
# Section: 2.4 The Password Hash
# Run on: security-core VM 220 (root)
# Script 9 of chapter 2 in this part

umask 077; script -q -c 'OPENSEARCH_JAVA_HOME=/usr/share/wazuh-indexer/jdk /usr/share/wazuh-indexer/plugins/opensearch-security/tools/hash.sh' /root/ai-defense-reader.hash.transcript
