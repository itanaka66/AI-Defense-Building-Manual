for p in 1701 1873; do echo "===== PID $p ====="; ls -l /proc/$p/fd 2>/dev/null | grep -E 'alerts(\.json|/)|ossec-alerts'; done
