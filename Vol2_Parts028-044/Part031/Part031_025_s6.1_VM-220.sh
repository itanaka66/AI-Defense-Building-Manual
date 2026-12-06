for p in 1701 1873; do
  echo "===== PID $p ====="
  ps -p "$p" -o pid,user,group,comm
  ls -l "/proc/$p/fd" 2>/dev/null | grep -E 'alerts.*json|ossec-alerts.*json'
done
