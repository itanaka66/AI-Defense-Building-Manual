# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 145 — Chapter 2: The Schema Migration
# Section: 2.2 Stopping the Service
# Run on: VM 230
# Script 4 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm the service has stopped and no process is using the DB
# Changes: none (read-only)

systemctl is-active ai-defense-manager; pgrep -a -f '[u]vicorn'
