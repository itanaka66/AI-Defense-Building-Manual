# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 98 — Chapter 3: Auditing the Differences Between Production and Shadow
# Run on: VM 230
# Script 1 of chapter 3 in this part

set -e

PROD=/opt/ai-defense-manager
SHADOW=/var/tmp/ai-defense-manager-shadow

echo "===== PYTHON FILE LIST DIFFERENCE ====="
diff -u \
  <(cd "$PROD" && find app -type f -name '*.py' | sort) \
  <(cd "$SHADOW" && find app -type f -name '*.py' | sort) || true

echo
echo "===== CONTENT DIFFERENCE SUMMARY ====="
python3 - "$PROD" "$SHADOW" <<'PY'
import hashlib
import pathlib
import sys

prod = pathlib.Path(sys.argv[1]) / "app"
shadow = pathlib.Path(sys.argv[2]) / "app"

pfiles = {p.relative_to(prod) for p in prod.rglob("*.py") if p.is_file()}
sfiles = {p.relative_to(shadow) for p in shadow.rglob("*.py") if p.is_file()}

print("PRODUCTION_PYTHON_FILES:", len(pfiles))
print("SHADOW_PYTHON_FILES:", len(sfiles))
print("PRODUCTION_ONLY:", len(pfiles - sfiles))
print("SHADOW_ONLY:", len(sfiles - pfiles))

changed = []
for rel in sorted(pfiles & sfiles):
    a = hashlib.sha256((prod / rel).read_bytes()).hexdigest()
    b = hashlib.sha256((shadow / rel).read_bytes()).hexdigest()
    if a != b:
        changed.append(str(rel))

print("CONTENT_DIFFERENCES:", len(changed))
for name in changed:
    print("DIFFERENT:", name)
PY

echo
echo "===== FIFTH AGENT FILES ====="
stat -c '%n | %s bytes | %y' \
  "$PROD/app/agents/security_report.py" \
  "$PROD/app/schemas/security_report.py" \
  "$SHADOW/app/agents/security_report.py" \
  "$SHADOW/app/schemas/security_report.py"

echo
echo "===== KEY INTEGRATION FILES ====="
for f in \
  app/agents/security_analysis_orchestrator.py \
  app/schemas/security_analysis_response.py \
  app/api/analysis.py \
  app/api/wazuh.py
do
  echo "--- $f"
  sha256sum "$PROD/$f" "$SHADOW/$f"
done
