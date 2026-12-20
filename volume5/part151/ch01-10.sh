# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 151 — Chapter 1: Examining LXC401
# Section: 1.7 How the Management Screen (81) and the API (3000) Relate
# Run on: PVE host
# Script 10 of chapter 1 in this part

pct exec 401 -- sh -c 'grep -RnsE "listen .*81|proxy_pass.*3000|127\.0\.0\.1:3000|localhost:3000" /etc/nginx /data/nginx 2>/dev/null | head -n 60'
