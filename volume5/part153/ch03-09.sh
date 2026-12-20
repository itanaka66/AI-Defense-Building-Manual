# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 153 — Chapter 3: Creating the Executor
# Section: 3.2 Trying the Executor
# Run on: LXC401
# Script 9 of chapter 3 in this part

printf '%s\n' '{"action":"status","command":"nft flush ruleset"}' | /usr/local/libexec/firewall-executor
