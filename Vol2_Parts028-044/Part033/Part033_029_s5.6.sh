pct exec 103 -- bash -lc '
echo "===== LOADED RULES ====="
curl -fsS http://127.0.0.1:9090/api/v1/rules |
python3 -c "
import json,sys
d=json.load(sys.stdin)
groups=d.get(\"data\",{}).get(\"groups\",[])
rules=[r for g in groups for r in g.get(\"rules\",[]) if r.get(\"name\", \"\").startswith((\"WazuhCollector\", \"SecurityCore\"))]
print(\"RULE_COUNT:\",len(rules))
for r in rules:
    print(r.get(\"name\"), \"|\", r.get(\"health\"), \"|\", r.get(\"state\"))
"

echo "===== ACTIVE ALERTS ====="
curl -fsS http://127.0.0.1:9090/api/v1/alerts |
python3 -c "
import json,sys
d=json.load(sys.stdin)
alerts=d.get(\"data\",{}).get(\"alerts\",[])
selected=[a for a in alerts if a.get(\"labels\",{}).get(\"component\") in (\"wazuh-collector\", \"node-exporter\")]
print(\"ACTIVE_ALERT_COUNT:\",len(selected))
for a in selected:
    print(a.get(\"labels\",{}).get(\"alertname\"), \"|\", a.get(\"state\"), \"|\", a.get(\"labels\",{}).get(\"severity\"))
"
'
