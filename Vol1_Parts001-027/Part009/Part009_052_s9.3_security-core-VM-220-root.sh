grep -h '"rule":{"level":5,"description":"Systemd: Service exited due to a failure."' \
  /var/ossec/logs/alerts/2026/Nov/ossec-alerts-20.json \
  | tail -n 20 \
  | python3 -c '
import sys,json,re
pattern = re.compile(r"[A-Za-z0-9_.@:-]+\.service")
for line in sys.stdin:
    try:
        x=json.loads(line)
        raw=x.get("full_log") or ""
        units=sorted(set(pattern.findall(raw)))
        print(json.dumps({
            "timestamp": x.get("timestamp"),
            "agent": x.get("agent",{}).get("name"),
            "service_units": units,
            "full_log_present": bool(raw)
        }, ensure_ascii=False))
    except Exception:
        print("JSON_PARSE_ERROR")
'
