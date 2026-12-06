cd /opt/ai-defense-manager

echo "===== MAIN.PY HEALTH / READY IMPLEMENTATION ====="
sed -n '95,155p' app/main.py

echo
echo "===== SYSTEMD EXECUTION DETAILS ====="
systemctl show ai-defense-manager.service \
  -p ExecStart -p Environment -p EnvironmentFiles \
  -p WorkingDirectory -p User -p MainPID

echo
echo "===== RUNNING PROCESS FULL COMMAND ====="
tr '\0' ' ' < /proc/724/cmdline
echo

echo
echo "===== ROUTE REGISTRATION IN SOURCE ====="
grep -R -n -E '"/ready"|"/health"' app
