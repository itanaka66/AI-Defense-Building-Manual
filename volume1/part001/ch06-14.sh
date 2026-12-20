# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 6: Initial OS Setup
# Section: 6.6 Extending the Root Volume
# Run on: security-core VM 220 (root)
# Script 14 of chapter 6 in this part

lvextend -r -l +100%FREE /dev/ubuntu-vg/ubuntu-lv
