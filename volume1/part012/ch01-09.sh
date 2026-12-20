# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 1: Creating the AI Analysis Service
# Section: 1.3 Switching Models
# Run on: VM 230 ai-defense-manager (root)
# Script 9 of chapter 1 in this part

sed -i 's/MODEL_NAME = "gemma4:12b"/MODEL_NAME = "qwen3:8b"/' /opt/ai-defense-manager/app/services/ai_analysis.py
