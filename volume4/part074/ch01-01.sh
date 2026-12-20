# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 74 — Chapter 1: Isolating Why There Are 0 Events
# Section: 1.1 How the Indexer Search Works
# Run on: VM 220
# Script 1 of chapter 1 in this part

set -euo pipefail
cd /opt/ai-defense-relay

echo "===== 1. RELAY INDEXER QUERY IMPLEMENTATION ====="
sed -n '220,280p' relay.py

echo
echo "===== 2. RELAY ALERT RESPONSE SHAPE ====="
sed -n '180,225p' relay.py

echo
echo "===== 3. INDEXER CONNECTION SETTINGS (NAMES ONLY) ====="
grep -nE 'INDEXER_URL|INDEXER_HOST|INDEXER_PORT|INDEXER_INDEX|INDEXER_AUTH|INDEXER_TLS|requests\.|urllib3|httpx|opensearch' relay.py \
  | sed -E 's/(INDEXER_AUTH|INDEXER_PASSWORD|API_TOKEN)/[SECRET_VARIABLE]/g'

echo
echo "===== SOURCE INSPECTION COMPLETE ====="
