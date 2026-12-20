# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 11 — Chapter 2: Directories and the Run-As User
# Section: 2.1 Directory Layout
# Run on: VM 230 ai-defense-manager (root)
# Script 3 of chapter 2 in this part

find /opt/ai-defense-manager -maxdepth 2 -type d -not -path '*/venv*' | sort
