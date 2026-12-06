# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: search for existing mock tests of the AI analysis function
# Changes: none (read-only)
grep -R -n -E '_analyze_events_unlimited|AsyncClient|api/chat|AIAnalysisProposal' /var/tmp/ai-defense-manager-shadow/tests --include='test_*.py'
