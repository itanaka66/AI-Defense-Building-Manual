# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 145 — Chapter 3: Assigning Principal IDs
# Section: 3.1 Looking for a Basis for the Assignment
# Run on: VM 230
# Script 3 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: search for actual principal IDs left in production, the shadow, settings files and documents
# Changes: none (read-only)

grep -RInI --exclude-dir=venv --exclude-dir=__pycache__ --exclude='*.db' --exclude='*.pyc' --exclude='*.sqlite*' -E 'principal_id|principal-id|principal[[:space:]_-]+(admin|operator|client|verifier|executor)|ai-defense-(approval-operator|client)' /opt/ai-defense-manager /var/tmp/ai-defense-manager-shadow /etc/ai-defense-manager 2>/dev/null
