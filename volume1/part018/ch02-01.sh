# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 18 — Chapter 2: A Service That Saves the History
# Section: 2.1 Backup
# Run on: ai-defense-manager VM 230 (root)
# Script 1 of chapter 2 in this part

BACKUP="/root/ai-defense-backup-$(date +%Y%m%d-%H%M%S)" && install -d -m 700 "$BACKUP" && cd /opt/ai-defense-manager && cp --parents app/main.py app/api/analysis.py app/api/wazuh.py app/schemas/analysis.py app/schemas/analysis_proposal.py app/schemas/security_event.py app/core/config.py "$BACKUP" && chmod -R go-rwx "$BACKUP" && echo "BACKUP_DIR=$BACKUP" && find "$BACKUP" -type f -printf '%P\n' | sort
