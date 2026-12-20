# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 30 — Chapter 1: What the Hidden Directory Is
# Run on: VM 220
# Script 2 of chapter 1 in this part

grep -R -n -F --exclude='*.pyc' --exclude='*.log' '.acl-inheritance-test' /root /usr/local /etc 2>/dev/null | head -n 40
