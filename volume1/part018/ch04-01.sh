# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 18 — Chapter 4: Allowing Writes in systemd
# Section: 4.1 ReadWritePaths
# Run on: ai-defense-manager VM 230 (root)
# Script 1 of chapter 4 in this part

systemctl cat ai-defense-manager.service | grep -E '^(User|Group|ProtectSystem|ReadWritePaths|ReadOnlyPaths|WorkingDirectory|ExecStart)='
