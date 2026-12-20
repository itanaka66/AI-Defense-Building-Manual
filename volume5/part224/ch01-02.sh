# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 224 — Chapter 1: Placing the Public Key
# Run on: VM 230
# Script 2 of chapter 1 in this part

install -d -o root -g ai-defense -m 750 /etc/ai-defense-manager/credentials && cat > /etc/ai-defense-manager/credentials/firewall-evidence-ed25519.pub <<'EOF'
-----BEGIN PUBLIC KEY-----
MCowBQYDK2VwAyEAMhT8mE5VKr2/grbIytPfepgAna9Usl5D5jxh2D4jz1s=
-----END PUBLIC KEY-----
EOF
