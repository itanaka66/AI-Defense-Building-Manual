# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 20 — Chapter 4: Checks
# Section: 4.2 DB Files
# Run on: ai-defense-manager VM 230 (root)
# Script 2 of chapter 4 in this part

stat -c '%A (%a) %U:%G %n' /opt/ai-defense-manager/data /opt/ai-defense-manager/data/ai-defense.db /opt/ai-defense-manager/data/ai-defense.db-wal /opt/ai-defense-manager/data/ai-defense.db-shm 2>&1
