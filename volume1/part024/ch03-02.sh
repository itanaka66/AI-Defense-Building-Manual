# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 24 — Chapter 3: Is It Set Through Another Path?
# Section: 3.2 Startup Arguments and Environment Variables
# Run on: security-core VM 220 (root)
# Script 2 of chapter 3 in this part

pid=$(systemctl show wazuh-indexer -p MainPID --value); if [ "$pid" -gt 0 ]; then tr '\0' '\n' < "/proc/$pid/cmdline" | grep -Ei 'audit|opensearch.yml|config' | sed -E 's/(password|token|secret)([^=]*)=.*/\1\2=[REDACTED]/I'; else echo "Indexer PID not found"; fi
