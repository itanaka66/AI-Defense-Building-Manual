# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 46 — Chapter 4: The Data Path
# Run on: pve
# Script 1 of chapter 4 in this part

echo "===== VM230 AI DEFENSE MANAGER ====="
qm status 230
qm config 230 | grep -E '^(name|memory|cores|sockets|net[0-9]+|agent|onboot):'

echo
echo "===== VM101 OLLAMA ====="
qm status 101
qm config 101 | grep -E '^(name|memory|cores|sockets|net[0-9]+|agent|onboot):'

echo
echo "===== VM220 SECURITY CORE ====="
qm status 220
qm config 220 | grep -E '^(name|memory|cores|sockets|net[0-9]+|agent|onboot):'
