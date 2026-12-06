cd /opt/ai-defense-manager

echo "===== HEALTH ====="
curl -sS -i --max-time 5 http://127.0.0.1:8000/health | head -20

echo
echo "===== READINESS ====="
curl -sS -i --max-time 5 http://127.0.0.1:8000/ready | head -20

echo
echo "===== RUNNING PROCESS ====="
ps -p 724 -o pid,lstart,etime,args

echo
echo "===== SERVICE EXECUTION CONFIG ====="
systemctl show ai-defense-manager.service \
  -p WorkingDirectory -p ExecStart -p User -p MainPID
