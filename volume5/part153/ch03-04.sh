# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 153 — Chapter 3: Creating the Executor
# Section: 3.2 Trying the Executor
# Run on: LXC401
# Script 4 of chapter 3 in this part

printf '%s\n' '{"action":"dry_run","ip":"8.8.8.8","ttl":300}' | /usr/local/libexec/firewall-executor
