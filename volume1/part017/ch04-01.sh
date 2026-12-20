# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 17 — Chapter 4: Automatic Start
# Section: 4.1 The Current State
# Run on: VM 230
# Script 1 of chapter 4 in this part

systemctl is-enabled ai-defense-manager.service; systemctl is-active ai-defense-manager.service; systemctl show ai-defense-manager.service -p After -p Wants -p Restart -p RestartSec -p User -p Group
