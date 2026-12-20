# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 1: The Test Environment
# Section: 1.2 A Test-Only venv
# Run on: VM 230
# Script 8 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check whether pytest is installed as an OS package
# Changes: none

dpkg-query -W -f='${Status} ${Version}\n' python3-pytest
