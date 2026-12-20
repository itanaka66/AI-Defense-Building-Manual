# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 31 — Chapter 1: Finding Out How the Logs Are Switched
# Section: 1.4 Wazuh's Switching Settings
# Run on: VM 220
# Script 6 of chapter 1 in this part

grep -Ei 'rotat|compress|alerts\.json|alerts.*json' /var/ossec/logs/ossec.log | tail -80
