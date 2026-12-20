# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 21 — Chapter 5: Stopping Password Authentication and Root Login
# Section: 5.3 The Configuration File
# Run on: VM 230
# Script 6 of chapter 5 in this part

cat > /etc/ssh/sshd_config.d/00-local-hardening.conf <<'EOF'
PermitRootLogin no
PasswordAuthentication no
PubkeyAuthentication yes
KbdInteractiveAuthentication no
EOF
