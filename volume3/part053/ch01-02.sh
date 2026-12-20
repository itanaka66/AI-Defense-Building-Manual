# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 53 — Chapter 1: The Processing Flow
# Section: 1.2 Reading the Implementation
# Run on: VM 230
# Script 2 of chapter 1 in this part

echo "===== VM230: EVENT PIPELINE IMPLEMENTATION REVIEW ====="

cd /opt/ai-defense-manager

echo
echo "--- Wazuh Relay: conversion and fetch ---"
nl -ba app/services/wazuh_relay.py | sed -n '1,190p'

echo
echo "--- Event sanitizer ---"
nl -ba app/services/event_sanitizer.py | sed -n '1,180p'

echo
echo "--- AI analysis: payload and analysis flow ---"
nl -ba app/services/ai_analysis.py | sed -n '1,190p'

echo
echo "--- Security event schema ---"
nl -ba app/schemas/security_event.py | sed -n '1,150p'

echo
echo "--- Analysis schema ---"
nl -ba app/schemas/analysis.py | sed -n '1,200p'

echo
echo "--- Analysis proposal schema ---"
nl -ba app/schemas/analysis_proposal.py | sed -n '1,200p'

echo
echo "--- Analysis history service ---"
nl -ba app/services/analysis_history.py | sed -n '1,200p'

echo
echo "SOURCE_MODIFIED=NO"
echo "DATABASE_REQUESTED=NO"
echo "OLLAMA_REQUESTED=NO"
echo "LIVE_ALERTS_REQUESTED=NO"
