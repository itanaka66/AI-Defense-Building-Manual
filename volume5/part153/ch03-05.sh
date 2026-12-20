# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 153 — Chapter 3: Creating the Executor
# Section: 3.2 Trying the Executor
# Run on: LXC401
# Script 5 of chapter 3 in this part

printf '%s\n' '{"action":"dry_run","ip":"192.168.0.221","ttl":300}' | /usr/local/libexec/firewall-executor; printf 'exit_code=%s\n' "$?"
