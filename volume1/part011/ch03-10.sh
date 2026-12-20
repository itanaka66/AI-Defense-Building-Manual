# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 11 — Chapter 3: Base Packages
# Section: 3.3 Recording the Installed Packages
# Run on: VM 230 ai-defense-manager (root)
# Script 10 of chapter 3 in this part

/opt/ai-defense-manager/venv/bin/pip freeze > /opt/ai-defense-manager/requirements.lock
