# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 148 — Chapter 1: Cause
# Run on: VM 230
# Script 4 of chapter 1 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: search for existing mock tests of the AI analysis function
# Changes: none (read-only)
grep -R -n -E '_analyze_events_unlimited|AsyncClient|api/chat|AIAnalysisProposal' /var/tmp/ai-defense-manager-shadow/tests --include='test_*.py'
