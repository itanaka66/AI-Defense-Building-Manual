# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 18 — Chapter 4: Allowing Writes in systemd
# Section: 4.1 ReadWritePaths
# Run on: ai-defense-manager VM 230 (root)
# Script 2 of chapter 4 in this part

install -d -o root -g root -m 755 /etc/systemd/system/ai-defense-manager.service.d && cat > /etc/systemd/system/ai-defense-manager.service.d/20-sqlite.conf <<'EOF'
[Service]
ReadWritePaths=/opt/ai-defense-manager/data
EOF
chmod 644 /etc/systemd/system/ai-defense-manager.service.d/20-sqlite.conf && cat /etc/systemd/system/ai-defense-manager.service.d/20-sqlite.conf
