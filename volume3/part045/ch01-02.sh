# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 45 — Chapter 1: Checking the Current Environment
# Section: 1.2 State of Each Node
# Run on: pve
# Script 2 of chapter 1 in this part

echo "===== VM CONFIGURATION: SECURITY CORE ====="
qm config 220 | grep -E '^(name|memory|cores|net[0-9]+|agent|onboot):'

echo
echo "===== VM CONFIGURATION: AI DEFENSE MANAGER ====="
qm config 230 | grep -E '^(name|memory|cores|net[0-9]+|agent|onboot):'

echo
echo "===== VM CONFIGURATION: OLLAMA ====="
qm config 101 | grep -E '^(name|memory|cores|net[0-9]+|agent|onboot):'

echo
echo "===== QEMU GUEST AGENT AVAILABILITY ====="
for VM in 220 230 101; do
    echo "--- VM${VM} ---"
    qm guest cmd "$VM" ping 2>&1
done

echo
echo "===== CT109 POSTGRESQL HEALTH ====="
pct exec 109 -- bash -c '
systemctl is-active postgresql
pg_isready -h 127.0.0.1
ss -lntp | grep ":5432 "
'

echo
echo "===== CT134 QDRANT HEALTH ====="
pct exec 134 -- bash -c '
systemctl is-active qdrant 2>/dev/null || true
ss -lntp | grep -E ":6333|:6334" || true
'

echo
echo "===== CT129 OPEN WEBUI PROCESS ====="
pct exec 129 -- bash -c '
systemctl --no-pager --type=service --state=running 2>/dev/null |
grep -Ei "open.?webui|docker|podman" || true
'
