# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 24 — Chapter 3: Is It Set Through Another Path?
# Section: 3.2 Startup Arguments and Environment Variables
# Run on: security-core VM 220 (root)
# Script 3 of chapter 3 in this part

pid=$(systemctl show wazuh-indexer -p MainPID --value); if [ "$pid" -gt 0 ]; then tr '\0' '\n' < "/proc/$pid/environ" | grep -Ei 'audit|opensearch|config' | sed -E 's/=.*/=[VALUE HIDDEN]/'; else echo "Indexer PID not found"; fi
