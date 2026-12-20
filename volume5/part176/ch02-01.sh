# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 176 — Chapter 2: Trying It with a Test Table
# Section: 2.1 Confirming Removal at Expiry
# Run on: LXC401
# Script 1 of chapter 2 in this part

sh -c '
set -eu
TABLE=lifecycle_probe_20261213
nft add table inet "$TABLE"
trap '\''nft delete table inet lifecycle_probe_20261213 >/dev/null 2>&1 && echo CLEANUP_PASS'\'' EXIT
nft add set inet "$TABLE" dynamic_block_v4 "{ type ipv4_addr; flags timeout; timeout 15m; gc-interval 1m; }"
nft add element inet "$TABLE" dynamic_block_v4 "{ 203.0.113.77 timeout 2s }"
echo "=== REGISTERED ELEMENT ==="
nft get element inet "$TABLE" dynamic_block_v4 "{ 203.0.113.77 }"
sleep 3
echo "=== EXPIRY CHECK ==="
if nft get element inet "$TABLE" dynamic_block_v4 "{ 203.0.113.77 }" >/dev/null 2>&1; then
  echo "FAIL: element still present"
  exit 1
else
  echo "TIMEOUT_EXPIRY_PASS"
fi
'
