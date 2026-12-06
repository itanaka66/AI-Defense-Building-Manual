pct exec 109 -- bash -c '
PID=$(ps -eo pid,args | awk '\''$2=="/var/ossec/bin/wazuh-logcollector" {print $1; exit}'\'')
echo "===== WAZUH LOGCOLLECTOR IDENTITY ====="
if [ -n "$PID" ]; then
    ps -o pid,ppid,user,group,comm,args -p "$PID"
else
    echo "wazuh-logcollector process not found"
fi

echo "===== WAZUH ORIGINAL LOG ACCESS ====="
runuser -u wazuh -- test -r /var/log/postgresql/postgresql-17-main.log \
  && echo "Readable" || echo "Not readable (expected)"
'
