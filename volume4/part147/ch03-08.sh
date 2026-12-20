# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 147 — Chapter 3: Putting It into Production
# Section: 3.3 Running the Whole Production Test Suite
# Run on: VM 230
# Script 8 of chapter 3 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check where the test DB schema is initialized
# Changes: none (read-only)
grep -n -A 35 -B 10 'class TestAnalysisHistoryPolicy' /opt/ai-defense-manager/tests/test_analysis_history_policy.py
