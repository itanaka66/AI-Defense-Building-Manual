# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 230 — Chapter 2: Checking the Service Environment
# Run on: VM 230
# Script 4 of chapter 2 in this part

systemctl show ai-defense-manager.service -p MainPID -p ActiveEnterTimestamp -p ExecMainStartTimestamp -p ExecMainStartTimestampMonotonic
