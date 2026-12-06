echo "===== GUEST AGENT SERVICE ====="
systemctl is-active qemu-guest-agent
systemctl status qemu-guest-agent --no-pager -l | head -25

echo
echo "===== WAZUH MANAGER STATUS ====="
systemctl is-active wazuh-manager
systemctl status wazuh-manager --no-pager -l | head -25

echo
echo "===== OSSEC LOCALFILE DEFINITIONS ====="
python3 - <<'PY'
import xml.etree.ElementTree as ET

p = "/var/ossec/etc/ossec.conf"
s = open(p, encoding="utf-8").read()
s = s.split("</ossec_config>", 1)[0] + "</ossec_config>"

root = ET.fromstring(s)
for i, e in enumerate(root.findall("localfile"), 1):
    print(
        f"LOCALFILE {i}: "
        f"FORMAT={e.findtext('log_format')} "
        f"LOCATION={e.findtext('location')}"
    )
PY
