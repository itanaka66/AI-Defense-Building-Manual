# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 98 — Chapter 3: Auditing the Differences Between Production and Shadow
# Run on: VM 230
# Script 3 of chapter 3 in this part

set -e

PROD=/opt/ai-defense-manager
SHADOW=/var/tmp/ai-defense-manager-shadow

echo "===== DEPENDENCY LOCK ====="
if cmp -s "$PROD/requirements.lock" "$SHADOW/requirements.lock"; then
  echo "REQUIREMENTS_LOCK: IDENTICAL"
else
  echo "REQUIREMENTS_LOCK: DIFFERENT"
  diff -u "$PROD/requirements.lock" "$SHADOW/requirements.lock" || true
fi

echo
echo "===== ROOT DEPENDENCY / CONFIG FILES ====="
for f in requirements.txt requirements.lock pyproject.toml setup.cfg pytest.ini alembic.ini; do
  if [ -f "$PROD/$f" ]; then
    printf '%s: ' "$f"
    sha256sum "$PROD/$f" | awk '{print $1}'
  fi
done

echo
echo "===== NON-PYTHON APP FILE DIFFERENCES ====="
diff -u \
  <(cd "$PROD" && find app -type f ! -name '*.py' ! -path '*/__pycache__/*' | sort) \
  <(cd "$SHADOW" && find app -type f ! -name '*.py' ! -path '*/__pycache__/*' | sort) || true

echo
echo "===== NON-PYTHON APP CONTENT CHECK ====="
python3 - "$PROD/app" "$SHADOW/app" <<'PY'
import hashlib
import pathlib
import sys

prod = pathlib.Path(sys.argv[1])
shadow = pathlib.Path(sys.argv[2])

def files(root):
    return {
        p.relative_to(root)
        for p in root.rglob("*")
        if p.is_file()
        and p.suffix != ".py"
        and "__pycache__" not in p.parts
    }

a, b = files(prod), files(shadow)
print("PRODUCTION_FILES:", len(a))
print("SHADOW_FILES:", len(b))
print("PRODUCTION_ONLY:", len(a - b))
print("SHADOW_ONLY:", len(b - a))

changed = []
for rel in sorted(a & b):
    h1 = hashlib.sha256((prod / rel).read_bytes()).hexdigest()
    h2 = hashlib.sha256((shadow / rel).read_bytes()).hexdigest()
    if h1 != h2:
        changed.append(str(rel))

print("CONTENT_DIFFERENCES:", len(changed))
for name in changed:
    print("DIFFERENT:", name)
PY
