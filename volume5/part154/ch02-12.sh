# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 154 — Chapter 2: Checking a Set with Timeout
# Section: 2.5 Which Network Namespace
# Run on: PVE host
# Script 12 of chapter 2 in this part

readlink /proc/1/ns/net && pct exec 401 -- readlink /proc/1/ns/net
