# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 45 — Chapter 1: Checking the Current Environment
# Section: 1.4 The Path from Wazuh to PostgreSQL
# Run on: pve
# Script 4 of chapter 1 in this part

echo "===== CT109: WAZUH / COLLECTOR SERVICES ====="
pct exec 109 -- bash -c '
systemctl list-units --type=service --state=running --no-pager |
grep -Ei "wazuh|collector|security|alert|agent" || true
'

echo
echo "===== CT109: RELATED PROCESSES (NAMES ONLY) ====="
pct exec 109 -- bash -c '
ps -eo comm= |
sort -u |
grep -Ei "wazuh|collector|python|postgres" || true
'

echo
echo "===== CT109: LISTENING PORTS ====="
pct exec 109 -- bash -c '
ss -lntp |
grep -E ":5432([[:space:]]|$)" || true
'

echo
echo "===== VM220: WAZUH INTEGRATION CONFIGURATION (SAFE SUMMARY) ====="
qm guest exec 220 -- bash -lc '
python3 - <<'"'"'PY'"'"'
import xml.etree.ElementTree as ET
p="/var/ossec/etc/ossec.conf"
try:
    root=ET.parse(p).getroot()
    for tag in ("alerts","logging","integration","remote","auth"):
        for e in root.findall(tag):
            if tag == "integration":
                print("integration:",
                      "name="+str(e.findtext("name")),
                      "group="+str(e.findtext("group")),
                      "alert_format="+str(e.findtext("alert_format")))
            elif tag == "alerts":
                print("alerts:",
                      {x.tag:x.text for x in e if x.tag in
                       ("log_alert_level","email_alert_level","use_geoip","jsonout","alerts_log")})
            elif tag == "logging":
                print("logging:",
                      {x.tag:x.text for x in e if x.tag in
                       ("log_format","log_level","jsonout_output")})
            else:
                print(tag+": configured")
except Exception as ex:
    print("CONFIG_READ_ERROR:",type(ex).__name__)
PY
'
