# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 17 — Chapter 2: The systemd Service
# Section: 2.2 Registering
# Run on: VM 230
# Script 5 of chapter 2 in this part

systemctl daemon-reload && systemctl show ai-defense-manager.service -p LoadState -p ActiveState -p UnitFileState -p User -p Group -p ExecStart
