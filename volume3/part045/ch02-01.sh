# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 45 — Chapter 2: Finding Where the Configuration File Is Broken
# Section: 2.1 Position of the Error
# Run on: pve
# Script 1 of chapter 2 in this part

echo "===== CT109: FILTER SERVICE METADATA ====="
pct exec 109 -- systemctl show postgresql-wazuh-filter.service \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p User \
  -p FragmentPath

echo
echo "===== CT109: FILTER PROCESS EXECUTABLE ====="
pct exec 109 -- bash -c '
PID=$(systemctl show postgresql-wazuh-filter.service -p MainPID --value)
if [ -n "$PID" ] && [ "$PID" != "0" ]; then
    printf "PID=%s\n" "$PID"
    readlink "/proc/$PID/exe"
    readlink "/proc/$PID/cwd"
fi
'

echo
echo "===== VM220: OSSEC XML PARSE ERROR LOCATION ====="
qm guest exec 220 -- bash -lc '
python3 - <<'"'"'PY'"'"'
import xml.etree.ElementTree as ET
p="/var/ossec/etc/ossec.conf"
try:
    ET.parse(p)
    print("XML_PARSE=OK")
except ET.ParseError as e:
    print("XML_PARSE=ERROR")
    print("DETAIL=",str(e))
    print("POSITION=",getattr(e,"position",None))
PY
'

echo
echo "===== VM220: OSSEC CONFIG FILE METADATA ====="
qm guest exec 220 -- bash -lc '
stat -c "SIZE=%s bytes MODIFIED=%y OWNER=%U:%G MODE=%a" /var/ossec/etc/ossec.conf
'
