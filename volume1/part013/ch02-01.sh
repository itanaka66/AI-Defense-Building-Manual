# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 2: Preparing the Definition Files
# Section: 2.1 Backup
# Run on: security-core VM 220 (root)
# Script 1 of chapter 2 in this part

backup_dir="/root/wazuh-security-backup-$(date +%Y%m%d-%H%M%S)" && install -d -m 700 "$backup_dir" && cp -a /etc/wazuh-indexer/opensearch-security/{roles.yml,roles_mapping.yml,internal_users.yml} "$backup_dir/" && chmod 600 "$backup_dir"/* && echo "BACKUP_OK: $backup_dir"
