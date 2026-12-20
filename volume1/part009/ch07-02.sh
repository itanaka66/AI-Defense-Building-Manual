# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 7: Checking Time Synchronization
# Section: 7.2 PostgreSQL (LXC 109)
# Run on: security-core VM 220 (root)
# Script 2 of chapter 7 in this part

echo "=== TIME SYNC SERVICES ==="
systemctl is-active chrony.service systemd-timesyncd.service ntp.service 2>/dev/null

echo
echo "=== TIME SYNC STATUS ==="
systemctl list-units --type=service --all --no-legend \
  | grep -Ei 'chrony|timesyncd|ntp' \
  | sed -E 's/[[:space:]]+/ /g'
