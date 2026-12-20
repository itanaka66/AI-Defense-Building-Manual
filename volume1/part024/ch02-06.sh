# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 24 — Chapter 2: Reading the Security Plugin's Code
# Section: 2.3 javap
# Run on: security-core VM 220 (root)
# Script 6 of chapter 2 in this part

find /usr/share/wazuh-indexer /usr/lib/jvm -type f \( -name 'jcmd' -o -name 'jstack' -o -name 'javap' \) -print 2>/dev/null | head -n 30
