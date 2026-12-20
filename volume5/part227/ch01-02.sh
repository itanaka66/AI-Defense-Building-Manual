# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 227 — Chapter 1: Checking the Current Layout
# Run on: LXC401
# Script 2 of chapter 1 in this part

find /usr/local/libexec/firewall-executor-test -maxdepth 1 -type f -printf '%f %s bytes\n' | sort
