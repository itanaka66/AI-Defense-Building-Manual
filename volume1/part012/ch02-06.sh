# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 2: Investigating Why No Response Came Back
# Section: 2.1 Ollama's State
# Run on: VM 230 ai-defense-manager (root)
# Script 6 of chapter 2 in this part

grep -n 'analysis_timeout_seconds' /opt/ai-defense-manager/app/core/config.py
