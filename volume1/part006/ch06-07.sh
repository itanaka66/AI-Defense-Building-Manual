# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 6: Minimal ACLs on the Per-Day Directories
# Section: 6.4 Inheritance by Future Year and Month Directories
# Run on: security-core VM 220 (root)
# Script 7 of chapter 6 in this part

find /var/ossec/logs/alerts -maxdepth 1 -type d -name '.acl-inheritance-test.*' -print -exec rm -rf {} +
