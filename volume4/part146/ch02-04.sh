# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 146 — Chapter 2: AI Analysis Test
# Section: 2.3 Two Problems Found
# Run on: VM 230
# Script 4 of chapter 2 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: locate the code that records the analysis_created audit log
# Changes: none (read-only)
grep -R -n --include='*.py' -E 'analysis_created|actor_principal_id|write_audit|audit_logs' /opt/ai-defense-manager/app
