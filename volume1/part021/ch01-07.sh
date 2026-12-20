# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 21 — Chapter 1: The Current State of SSH
# Section: 1.1 The State of Public Key Registration
# Run on: VM 230
# Script 7 of chapter 1 in this part

wc -l -c /home/aidefense/.ssh/authorized_keys && awk '{print "LINE", NR, "FIELD1=" $1, "LENGTH=" length($0)}' /home/aidefense/.ssh/authorized_keys
