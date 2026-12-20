# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 163 — Chapter 3: Checking
# Section: 3.1 Invalid Authorizations and Existing Operations
# Run on: LXC401
# Script 1 of chapter 3 in this part

printf '%s' '{"action":"authorize","token":"invalid-test-token"}' | /usr/local/libexec/firewall-executor; printf 'exit_code=%s\n' "$?"
