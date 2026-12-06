echo "===== TEST CT 110 CONFIG ====="
pct config 110 | grep -E '^(hostname|net0|onboot|rootfs|memory|cores):'

echo "===== TEST CT 110 STATUS ====="
pct status 110

echo "===== PRODUCTION CT 109 STATUS ====="
pct status 109
