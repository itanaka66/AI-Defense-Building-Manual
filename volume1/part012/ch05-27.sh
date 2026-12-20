# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 5: Investigating Integration with Wazuh
# Section: 5.6 The Indexer's Security Settings
# Run on: security-core VM 220 (root)
# Script 27 of chapter 5 in this part

curl --cacert /etc/wazuh-indexer/certs/root-ca.pem -sS --max-time 5 -o /dev/null -w 'HTTP_STATUS=%{http_code}\n' https://127.0.0.1:9200/_plugins/_security/health
