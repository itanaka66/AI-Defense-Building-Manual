# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 10: Checking Operation
# Section: 10.1 Checking Internal Connections
# Run on: security-core VM 220 (root)
# Script 1 of chapter 10 in this part

echo "===== Indexer ====="
curl -k -s -o /dev/null -w "HTTP %{http_code}\n" https://127.0.0.1:9200

echo "===== Wazuh API ====="
curl -k -s -o /dev/null -w "HTTP %{http_code}\n" https://127.0.0.1:55000

echo "===== Dashboard ====="
curl -k -s -o /dev/null -w "HTTP %{http_code}\n" https://127.0.0.1
