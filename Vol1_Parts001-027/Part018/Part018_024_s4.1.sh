install -d -o root -g root -m 755 /etc/systemd/system/ai-defense-manager.service.d && cat > /etc/systemd/system/ai-defense-manager.service.d/20-sqlite.conf <<'EOF'
[Service]
ReadWritePaths=/opt/ai-defense-manager/data
EOF
chmod 644 /etc/systemd/system/ai-defense-manager.service.d/20-sqlite.conf && cat /etc/systemd/system/ai-defense-manager.service.d/20-sqlite.conf
