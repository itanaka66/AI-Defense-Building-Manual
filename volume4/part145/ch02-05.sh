# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 145 — Chapter 2: The Schema Migration
# Section: 2.3 Migrating
# Run on: VM 230
# Script 5 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the owner and permissions of the production DB and data directory
# Changes: none (read-only)

stat -c '%U:%G %a %n' /opt/ai-defense-manager/data /opt/ai-defense-manager/data/ai-defense.db
