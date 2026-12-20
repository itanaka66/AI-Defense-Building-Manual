# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 112 — Chapter 1: Building the API
# Section: 1.1 The Router
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify the creation state and syntax of the shadow execution API router
# Changes: none (read and syntax check only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

test -f app/api/executions.py && echo "FILE_EXISTS" || echo "FILE_MISSING"
wc -l app/api/executions.py 2>&1
tail -35 app/api/executions.py 2>&1
/opt/ai-defense-manager/venv/bin/python -m py_compile app/api/executions.py \
  && echo "PY_COMPILE_OK" || echo "PY_COMPILE_FAILED"
