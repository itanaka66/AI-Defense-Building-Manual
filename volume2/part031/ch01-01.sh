# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 31 — Chapter 1: Finding Out How the Logs Are Switched
# Section: 1.1 The logrotate Settings
# Run on: VM 220
# Script 1 of chapter 1 in this part

grep -R -n -E 'alerts\.json|/var/ossec/logs/alerts|copytruncate|rotate|compress' /etc/logrotate.conf /etc/logrotate.d /var/ossec/etc 2>/dev/null | head -160
