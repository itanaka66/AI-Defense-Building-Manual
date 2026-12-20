# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 2: The Run-As User and Runtime Environment
# Section: 2.2 A Python Virtual Environment
# Run on: security-core VM 220 (root)
# Script 10 of chapter 2 in this part

install -d -o ai-defense-relay -g ai-defense-relay -m 750 /opt/ai-defense-relay && runuser -u ai-defense-relay -- python3 -m venv /opt/ai-defense-relay/venv
