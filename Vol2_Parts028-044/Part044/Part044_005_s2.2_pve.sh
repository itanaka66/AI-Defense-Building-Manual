echo "===== CT310 POSTGRESQL SERVICE STATUS ====="
pct exec 310 -- systemctl status postgresql --no-pager

echo
echo "===== POSTGRESQL CLUSTER LIST ====="
pct exec 310 -- pg_lsclusters

echo
echo "===== POSTGRESQL LOCAL READINESS ====="
pct exec 310 -- pg_isready -h 127.0.0.1

echo
echo "===== POSTGRESQL LISTENING SOCKETS ====="
pct exec 310 -- ss -lntp

echo
echo "===== CT310 NETWORK INTERFACES ====="
pct exec 310 -- ip -brief address

echo
echo "===== CT310 NETWORK ROUTES ====="
pct exec 310 -- ip route
