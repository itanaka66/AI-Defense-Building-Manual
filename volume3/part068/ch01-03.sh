# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 68 — Chapter 1: What the Isolated Environment Needs
# Section: 1.2 Checking the Configuration for Secrets
# Run on: VM 220
# Script 3 of chapter 1 in this part

echo "===== VM220: ISOLATED CONFIG SECRET-SAFETY PREFLIGHT ====="

python3 - <<'PY'
import xml.etree.ElementTree as ET

path = "/var/ossec/etc/ossec.conf"
root = ET.parse(path).getroot()

sensitive = ("password", "passwd", "secret", "token", "private", "credential", "api_key")
found = []

for elem in root.iter():
    tag = elem.tag.lower()
    if any(word in tag for word in sensitive):
        found.append((elem.tag, bool((elem.text or "").strip())))

print("SENSITIVE_ELEMENT_COUNT=" + str(len(found)))
for tag, has_value in found:
    print(f"ELEMENT={tag} VALUE_PRESENT={'YES' if has_value else 'NO'}")
PY

echo
echo "--- External credential file references (paths only) ---"
grep -nEi '<(password|key|token|certificate|ca|ssl|pem|credential)[^>]*>' \
  /var/ossec/etc/ossec.conf \
  | sed -E 's#>([^<]+)<#>[REDACTED]<#g' || true

echo
echo "READ_ONLY_SECRET_PREFLIGHT=YES"
echo "NO_FILES_CREATED=YES"
echo "NO_SERVICES_RESTARTED=YES"
