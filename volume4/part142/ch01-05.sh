# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 1: The Test Environment
# Section: 1.1 Tests Do Not Touch the Production DB
# Run on: VM 230
# Script 5 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check for shared pytest settings and fixtures
# Changes: none

find /opt/ai-defense-manager/tests -maxdepth 2 -type f \( -name 'conftest.py' -o -name 'pytest.ini' -o -name 'pyproject.toml' -o -name 'setup.cfg' \) -print
