# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 236 — Chapter 4: Measuring the Unit of Expiry Times
# Run on: LXC401
# Script 1 of chapter 4 in this part

sudo unshare --net -- /bin/sh -c 'set -eu; /usr/sbin/nft add table inet expire_probe; /usr/sbin/nft add set inet expire_probe probe "{ type ipv4_addr; flags timeout; timeout 900s; }"; /usr/sbin/nft add element inet expire_probe probe "{ 203.0.113.7 timeout 120s }"; /usr/sbin/nft -j list set inet expire_probe probe; /usr/sbin/nft delete table inet expire_probe' ; rc=$?; printf 'EXIT_CODE=%s\n' "$rc"
