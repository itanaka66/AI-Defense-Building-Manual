# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 151 — Chapter 1: Examining LXC401
# Section: 1.6 Where the Web Traffic Is Forwarded
# Run on: PVE host
# Script 9 of chapter 1 in this part

pct exec 401 -- sh -c "grep -HnE 'include|server_name|location|proxy_|upstream|set ' /data/nginx/proxy_host/*.conf /data/nginx/custom/*.conf"
