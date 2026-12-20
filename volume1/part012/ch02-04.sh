# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 2: Investigating Why No Response Came Back
# Section: 2.1 Ollama's State
# Run on: VM 101 ollama-gpu (root)
# Script 4 of chapter 2 in this part

journalctl -u ollama --since "2026-11-20 09:35:00" --no-pager -n 80
