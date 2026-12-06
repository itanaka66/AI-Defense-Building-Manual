systemctl reload prometheus

echo "=== SERVICE STATUS ==="
systemctl is-active prometheus

echo
echo "=== RECENT REMOTE WRITE LOGS ==="
journalctl -u prometheus --since "2 minutes ago" --no-pager \
  | grep -Ei 'remote|write|error|failed' \
  | tail -n 20
