# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 18 — Chapter 1: Checking the Current State
# Section: 1.4 Checking Where to Build It In
# Run on: ai-defense-manager VM 230 (root)
# Script 11 of chapter 1 in this part

cd /opt/ai-defense-manager && sed -n '1,320p' app/services/ai_analysis.py
