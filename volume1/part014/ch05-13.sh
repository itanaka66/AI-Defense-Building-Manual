# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 5: The systemd Service
# Section: 5.2 Checks Before Starting
# Run on: security-core VM 220 (root)
# Script 13 of chapter 5 in this part

systemctl daemon-reload && systemctl show ai-defense-relay.service -p LoadCredential -p User -p Group -p FragmentPath
