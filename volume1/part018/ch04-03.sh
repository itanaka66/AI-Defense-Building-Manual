# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 18 — Chapter 4: Allowing Writes in systemd
# Section: 4.1 ReadWritePaths
# Run on: ai-defense-manager VM 230 (root)
# Script 3 of chapter 4 in this part

systemd-analyze verify ai-defense-manager.service && systemctl daemon-reload && systemctl show ai-defense-manager.service -p ProtectSystem -p ReadWritePaths -p User -p Group
