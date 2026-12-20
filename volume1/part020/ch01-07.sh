# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 20 — Chapter 1: Why the Analysis Fails
# Section: 1.3 Model and Schema
# Run on: ai-defense-manager VM 230 (root)
# Script 7 of chapter 1 in this part

cd /opt/ai-defense-manager && grep -nE 'model|format|json_schema|response_format|ollama' app/services/ai_analysis.py
