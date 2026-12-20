# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 145 — Chapter 2: The Schema Migration
# Section: 2.2 Stopping the Service
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: prevent writes during the production DB migration
# Changes: stops ai-defense-manager.service

systemctl stop ai-defense-manager
