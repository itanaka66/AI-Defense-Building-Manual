# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 191 — Chapter 1: Checking the Specification
# Run on: LXC401
# Script 1 of chapter 1 in this part

dpkg-query -W -f='${Package} ${Version} ${Architecture}\n' nftables libnftables1 libnftnl11
