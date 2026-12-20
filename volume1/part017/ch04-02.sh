# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 17 — Chapter 4: Automatic Start
# Section: 4.1 The Current State
# Run on: VM 220
# Script 2 of chapter 4 in this part

systemctl is-enabled ai-defense-relay.service; systemctl is-active ai-defense-relay.service; systemctl show ai-defense-relay.service -p After -p Wants -p Restart -p RestartSec -p User -p Group
