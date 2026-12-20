# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 96 — Chapter 1: Investigating What Needs Separating
# Section: 1.1 Listening and the DB Location
# Run on: VM 230
# Script 1 of chapter 1 in this part

echo "===== LISTENING TCP PORTS ====="
ss -ltnp

echo
echo "===== API SERVICE UNIT LOCATION ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p MainPID -p ExecMainStartTimestamp \
  -p FragmentPath -p DropInPaths

echo
echo "===== REVERSE PROXY REFERENCES TO PORT 8000 ====="
for d in /etc/nginx /etc/caddy /etc/haproxy; do
  if [ -d "$d" ]; then
    grep -RInE '127\.0\.0\.1:8000|localhost:8000|:8000' "$d" \
      --include='*.conf' --include='Caddyfile' 2>/dev/null || true
  fi
done

echo
echo "===== SYSTEMD REFERENCES TO PORT 8000 ====="
grep -RInE '127\.0\.0\.1:8000|localhost:8000|--port 8000' \
  /etc/systemd/system \
  --include='*.service' --include='*.conf' 2>/dev/null || true
