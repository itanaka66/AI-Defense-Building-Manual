pct exec 103 -- bash -lc '
echo "===== WAZUH ALERT RULES ====="
curl -fsS "http://127.0.0.1:9090/api/v1/rules" \
  | python3 -c "
import json,sys
data=json.load(sys.stdin)
groups=data.get(\"data\",{}).get(\"groups\",[])
for group in groups:
    if group.get(\"name\", \"\").startswith(\"wazuh-\"):
        rules=group.get(\"rules\",[])
        print(\"GROUP:\", group[\"name\"])
        for rule in rules:
            print(
                rule.get(\"name\"),
                \"health=\" + str(rule.get(\"health\")),
                \"state=\" + str(rule.get(\"state\"))
            )
        print(\"COUNT:\", len(rules))
"

echo
echo "===== ACTIVE ALERT COUNT ====="
curl -fsS "http://127.0.0.1:9090/api/v1/alerts" \
  | python3 -c "
import json,sys
data=json.load(sys.stdin)
alerts=data.get(\"data\",{}).get(\"alerts\",[])
print(\"ACTIVE_ALERT_COUNT:\",len(alerts))
"
'
