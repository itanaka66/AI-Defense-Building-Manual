# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 68 — Chapter 2: Building the Isolated Environment
# Section: 2.1 Placing the Basic Files
# Run on: VM 220
# Script 1 of chapter 2 in this part

set -euo pipefail

SRC=/var/ossec
ROOT=/tmp/wazuh-rule-validation-20261124
CANDIDATE=/tmp/local_rules.xml.candidate-20261124

echo "===== VM220: BUILD ISOLATED WAZUH RULE VALIDATION ROOT ====="

test "$(id -u)" -eq 0
test -f "$CANDIDATE"
test ! -e "$ROOT"

mkdir -p "$ROOT"/{var/ossec/{bin,lib,etc/{rules,decoders,lists},ruleset/{rules,decoders}},lib/x86_64-linux-gnu,lib64}

echo
echo "--- 1. Copy analysisd and Wazuh runtime library ---"
cp -a "$SRC/bin/wazuh-analysisd" "$ROOT/var/ossec/bin/"
cp -a "$SRC/lib/libwazuhext.so" "$ROOT/var/ossec/lib/"

echo
echo "--- 2. Copy standard rules and decoders ---"
cp -a "$SRC/ruleset/rules/." "$ROOT/var/ossec/ruleset/rules/"
cp -a "$SRC/ruleset/decoders/." "$ROOT/var/ossec/ruleset/decoders/"
cp -a "$SRC/etc/decoders/." "$ROOT/var/ossec/etc/decoders/"

echo
echo "--- 3. Copy rule lists and local candidate ---"
cp -a "$SRC/etc/lists/." "$ROOT/var/ossec/etc/lists/"
install -o root -g root -m 0644 "$CANDIDATE" \
  "$ROOT/var/ossec/etc/rules/local_rules.xml"

echo
echo "--- 4. Create minimal non-secret analysisd configuration ---"
python3 - "$SRC/etc/ossec.conf" "$ROOT/var/ossec/etc/ossec.conf" <<'PY'
import sys
import xml.etree.ElementTree as ET

source, destination = sys.argv[1:3]
original = ET.parse(source).getroot()
new = ET.Element("ossec_config")

for tag in ("global", "alerts", "logging", "ruleset", "rule_test"):
    for node in original.findall(tag):
        new.append(node)

ET.indent(new, space="  ")
ET.ElementTree(new).write(
    destination, encoding="utf-8", xml_declaration=True
)
print("MINIMAL_CONFIG_CREATED=YES")
print("INCLUDED_SECTIONS=global,alerts,logging,ruleset,rule_test")
PY

echo
echo "--- 5. Copy required shared libraries ---"
ldd "$SRC/bin/wazuh-analysisd" |
awk '
  /=> \// {print $3}
  /^[[:space:]]*\// {print $1}
' | sort -u |
while read -r lib; do
  case "$lib" in
    /var/ossec/lib/*)
      ;;
    *)
      if [ -f "$lib" ]; then
        install -D -m 0755 "$lib" "$ROOT$lib"
      fi
      ;;
  esac
done

echo
echo "--- 6. Validate isolated configuration and candidate XML ---"
python3 - "$ROOT" <<'PY'
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

root = Path(sys.argv[1])
config = ET.parse(root / "var/ossec/etc/ossec.conf").getroot()
rules = ET.parse(root / "var/ossec/etc/rules/local_rules.xml").getroot()

print("ISOLATED_CONFIG_XML=VALID")
print("CANDIDATE_XML=VALID")
print("CANDIDATE_ROOT=" + rules.tag)
print("CANDIDATE_RULE_COUNT=" + str(len(rules.findall("rule"))))
print("CANDIDATE_RULE_IDS=" + ",".join(
    r.attrib["id"] for r in rules.findall("rule")
))
print("ISOLATED_STANDARD_RULE_COUNT=" + str(
    len(list((root / "var/ossec/ruleset/rules").glob("*.xml")))
))
print("ISOLATED_STANDARD_DECODER_COUNT=" + str(
    len(list((root / "var/ossec/ruleset/decoders").glob("*.xml")))
))
PY

echo
echo "--- 7. Run analysisd test inside isolated root ---"
/var/ossec/bin/wazuh-analysisd -t -D "$ROOT"
TEST_STATUS=$?
echo "ISOLATED_ANALYSISD_TEST_EXIT=$TEST_STATUS"

echo
echo "--- 8. Production integrity ---"
sha256sum \
  "$SRC/etc/rules/local_rules.xml" \
  "$CANDIDATE" \
  "$ROOT/var/ossec/etc/rules/local_rules.xml"

echo
echo "ISOLATED_VALIDATION_COMPLETE=YES"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
