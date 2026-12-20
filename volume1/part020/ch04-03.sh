# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 20 — Chapter 4: Checks
# Section: 4.3 Service Settings
# Run on: ai-defense-manager VM 230 (root)
# Script 3 of chapter 4 in this part

systemctl show ai-defense-manager.service -p User -p Group -p NoNewPrivileges -p ProtectSystem -p ProtectHome -p PrivateTmp -p PrivateDevices -p RestrictSUIDSGID -p LockPersonality -p ReadWritePaths
