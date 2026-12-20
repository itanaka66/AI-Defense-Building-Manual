# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 2: The Run-As User and Runtime Environment
# Section: 2.2 A Python Virtual Environment
# Run on: security-core VM 220 (root)
# Script 7 of chapter 2 in this part

dpkg-query -W -f='${Status} ${Version}\n' python3.12-venv 2>/dev/null || echo "PACKAGE_NOT_INSTALLED"
