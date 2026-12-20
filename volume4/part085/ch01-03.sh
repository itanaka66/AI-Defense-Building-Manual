# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 85 — Chapter 1: The Current Implementation and Tests
# Section: 1.2 Testing with the Correct Python
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== PROJECT PYTHON ENVIRONMENTS ====="
for p in \
  /opt/ai-defense-manager/.venv/bin/python \
  /opt/ai-defense-manager/venv/bin/python \
  /opt/venv/bin/python
do
  if [ -x "$p" ]; then
    echo "FOUND: $p"
    "$p" --version
    "$p" -c 'import pydantic; print("pydantic:", pydantic.__version__)' 2>&1
  fi
done

echo
echo "===== SERVICE EXECUTABLE ====="
systemctl show ai-defense-manager.service \
  --property=ExecStart --no-pager

echo
echo "===== PROJECT ROOT ====="
ls -ld .venv venv pyproject.toml requirements.txt 2>/dev/null
