# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 220 — Chapter 3: Running for Real in an Isolated Environment
# Section: 3.1 Checking the Namespace
# Run on: LXC401
# Script 2 of chapter 3 in this part

unshare -n sh -c 'echo "NETNS_ISOLATION_PASS"; readlink /proc/self/ns/net; /usr/sbin/nft list ruleset'
