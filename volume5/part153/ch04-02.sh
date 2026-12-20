# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 153 — Chapter 4: Allowing Only the Executor with sudo
# Section: 4.2 Trying sudo
# Run on: LXC401
# Script 2 of chapter 4 in this part

runuser -u firewall-executor -- sh -c "printf '%s\n' '{\"action\":\"status\"}' | sudo -n /usr/local/libexec/firewall-executor"
