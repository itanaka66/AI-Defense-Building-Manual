# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 153 — Chapter 3: Creating the Executor
# Section: 3.2 Trying the Executor
# Run on: LXC401
# Script 10 of chapter 3 in this part

runuser -u firewall-executor -- sh -c "printf '%s\n' '{\"action\":\"status\"}' | /usr/local/libexec/firewall-executor"
