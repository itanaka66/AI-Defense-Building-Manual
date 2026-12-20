# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 145 — Chapter 1: Backup Before the Migration
# Section: 1.1 Service and Free Space
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the environment for running the DB backup
# Changes: none (read-only)

df -h /var/backups/ai-defense-manager /opt/ai-defense-manager/data && command -v sqlite3
