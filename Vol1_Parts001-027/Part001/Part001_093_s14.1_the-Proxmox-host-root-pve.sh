echo "===== LXC103 CONFIG ====="
pct config 103

echo "===== LXC103 OS ====="
pct exec 103 -- cat /etc/os-release

echo "===== LXC103 MEMORY ====="
pct exec 103 -- free -h
