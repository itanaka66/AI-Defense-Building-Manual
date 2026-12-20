# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 6: Initial OS Setup
# Section: 6.3 Adding a Fixed IP to the Internal LAN (enp6s19)
# Run on: security-core VM 220 (root)
# Script 7 of chapter 6 in this part

cat > /etc/netplan/50-cloud-init.yaml <<'EOF'
network:
  version: 2
  ethernets:
    enp6s18:
      addresses:
        - 192.168.0.220/24
      routes:
        - to: default
          via: 192.168.0.1
    enp6s19:
      addresses:
        - 192.168.1.220/24
      dhcp4: false
      dhcp6: false
      accept-ra: false
EOF
