# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 5: Regenerating the Password and Managing It in a File
# Section: 5.2 Creating the Password and Hash
# Run on: security-core VM 220 (root)
# Script 9 of chapter 5 in this part

umask 077; IFS= read -r AI_DEFENSE_READER_PASSWORD < /root/ai-defense-reader.password; export AI_DEFENSE_READER_PASSWORD; OPENSEARCH_JAVA_HOME=/usr/share/wazuh-indexer/jdk /usr/share/wazuh-indexer/plugins/opensearch-security/tools/hash.sh -env AI_DEFENSE_READER_PASSWORD > /root/ai-defense-reader.new.hash && chmod 600 /root/ai-defense-reader.new.hash; unset AI_DEFENSE_READER_PASSWORD
