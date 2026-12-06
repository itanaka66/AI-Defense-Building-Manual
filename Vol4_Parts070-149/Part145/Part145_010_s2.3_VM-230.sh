# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the owner and permissions of the production DB and data directory
# Changes: none (read-only)

stat -c '%U:%G %a %n' /opt/ai-defense-manager/data /opt/ai-defense-manager/data/ai-defense.db
