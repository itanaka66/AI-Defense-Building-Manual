systemd-analyze verify ai-defense-manager.service && systemctl daemon-reload && systemctl show ai-defense-manager.service -p ProtectSystem -p ReadWritePaths -p User -p Group
