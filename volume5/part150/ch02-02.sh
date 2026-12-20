# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 150 — Chapter 2: Recording the User IP in a Diagnostic Log
# Section: 2.2 Adding the Diagnostic Log Settings
# Run on: PVE host
# Script 2 of chapter 2 in this part

# Run on: Proxmox VE host pve
# Run as: root
# Purpose: add temporary diagnostic log settings to NPM limited to the two target hosts
# Change: create two new diagnostic settings files in /data/nginx/custom/
pct exec 401 -- sh -lc 'set -eu
mkdir -p /data/nginx/custom
cat > /data/nginx/custom/http_top.conf <<'"'"'EOF'"'"'
map $host $ai_defense_diag_enabled {
    default 0;
    novel.easywrider.com 1;
    apinovel.easywrider.com 1;
}
log_format ai_defense_diag escape=json
    "{\"time\":\"$time_iso8601\",\"host\":\"$host\",\"remote_addr\":\"$remote_addr\",\"realip_remote_addr\":\"$realip_remote_addr\",\"cf_connecting_ip\":\"$http_cf_connecting_ip\",\"x_forwarded_for\":\"$http_x_forwarded_for\",\"request\":\"$request_method $uri\"}";
EOF
cat > /data/nginx/custom/server_proxy.conf <<'"'"'EOF'"'"'
access_log /data/logs/ai-defense-realip-diagnostic.log ai_defense_diag if=$ai_defense_diag_enabled;
EOF
chmod 644 /data/nginx/custom/http_top.conf /data/nginx/custom/server_proxy.conf
ls -l /data/nginx/custom'
