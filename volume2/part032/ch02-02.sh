# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 32 — Chapter 2: Partial Lines at Switching
# Section: 2.1 How Partial Lines Are Handled
# Run on: VM 220
# Script 2 of chapter 2 in this part

echo "===== COLLECTOR READ SETTINGS ====="
grep -n -E '^(MAX_ALERT_LINE_BYTES|READ_CHUNK_BYTES|POLL_INTERVAL|ALERT_FILE|STATE_FILE)[[:space:]]*=' /usr/local/lib/wazuh-collector/collector.py
echo "===== WRITE / ROTATION SETTINGS ====="
grep -n -E 'analysisd\.min_rotate_interval|monitord\.(day_wait|size_rotate|rotate_log|compress|keep_log_days)' /var/ossec/etc/internal_options.conf
