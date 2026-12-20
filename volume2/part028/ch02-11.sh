# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 28 — Chapter 2: The Collector Had Stopped
# Section: 2.4 The Second Cause
# Run on: security-core VM 220 (root)
# Script 11 of chapter 2 in this part

find /var/ossec/logs/alerts -maxdepth 1 -name '.acl-inheritance-test*' -printf '%M %u:%g %p\n'
