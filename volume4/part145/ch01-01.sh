# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 145 — Chapter 1: Backup Before the Migration
# Section: 1.1 Service and Free Space
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the service status right before the production migration
# Changes: none (read-only)

systemctl status ai-defense-manager --no-pager
