# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 18 — Chapter 1: Checking the Current State
# Section: 1.2 Existing DBs and DB Code
# Run on: ai-defense-manager VM 230 (root)
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager && find . -maxdepth 3 -type f \( -name '*.db' -o -name '*.sqlite' -o -name '*.sqlite3' \) -printf '%p\n' | sort
