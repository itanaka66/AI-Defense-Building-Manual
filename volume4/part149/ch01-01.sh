# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 149 — Chapter 1: Tests by Area
# Section: 1.1 List of Tests
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: identify the tests related to action decisions and policy
# Changes: none (file list only)
find /opt/ai-defense-manager/tests -maxdepth 1 -type f -printf '%f\n' | sort
