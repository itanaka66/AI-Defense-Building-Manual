# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 151 — Chapter 2: Putting in the Firewall Settings
# Section: 2.3 Writing the Configuration File
# Run on: PVE host
# Script 4 of chapter 2 in this part

pct exec 401 -- tee /etc/nftables.conf >/dev/null <<'EOF'
#!/usr/sbin/nft -f

flush ruleset

table inet filter {
    chain input {
        type filter hook input priority filter; policy drop;

        # Loopback
        iifname "lo" accept

        # Invalid packets and established connections
        ct state invalid drop
        ct state established,related accept

        # ICMP and ICMPv6 (network diagnostics and IPv6 operation)
        ip protocol icmp accept
        meta l4proto ipv6-icmp accept

        # SSH and Nginx Proxy Manager administration: trusted IPv4 LANs only
        ip saddr { 192.168.0.0/24, 192.168.1.0/24 } tcp dport { 22, 81 } accept

        # Public web and mail proxy services (IPv4 and IPv6)
        tcp dport { 80, 443, 25, 465, 587, 993, 4190 } accept
    }

    chain forward {
        type filter hook forward priority filter; policy accept;
    }

    chain output {
        type filter hook output priority filter; policy accept;
    }
}
EOF
