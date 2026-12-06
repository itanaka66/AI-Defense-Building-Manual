cd /opt/ai-defense-manager || exit 1

echo "===== EXISTING TIMEOUT MONITOR ====="
sed -n '1,240p' app/cli/execution_timeout_monitor.py

echo
echo "===== DEPENDENCY MONITOR ====="
sed -n '1,220p' app/services/dependency_monitor.py

echo
echo "===== DATABASE / LOGGING REFERENCES ====="
grep -R -n -E 'sqlite3.connect|DB_PATH|logging.basicConfig|logger\.|getLogger|print\(' \
  app/cli app/services | head -100

echo
echo "===== SERVICE EXECUTION IDENTITY ====="
systemctl show ai-defense-manager.service \
  -p User -p Group -p ProtectSystem -p ReadWritePaths \
  -p PrivateNetwork -p NoNewPrivileges

echo
echo "===== TIMER LAST / NEXT RUN ====="
systemctl list-timers ai-defense-execution-timeout.timer --no-pager

echo
echo "===== MONITOR DESIGN INSPECTION COMPLETE ====="
