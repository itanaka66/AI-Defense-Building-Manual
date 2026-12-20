# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 151 — Chapter 1: Examining LXC401
# Section: 1.5 Where the Mail Ports Are Forwarded
# Run on: PVE host
# Script 8 of chapter 1 in this part

pct exec 401 -- sh -c 'grep -HnE "^[[:space:]]*listen[[:space:]]|^[[:space:]]*proxy_pass[[:space:]]" /data/nginx/proxy_host/*.conf /data/nginx/stream/*.conf /data/nginx/custom/*.conf 2>/dev/null'
