# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 56 — Chapter 2: Accounts, Credentials and the DB
# Section: 2.3 How Credentials Are Passed, and the DB
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager

echo "===== VM230: SYSTEMD CREDENTIAL DELIVERY INSPECTION ====="

echo
echo "--- 1. LoadCredential directives (paths only) ---"
systemctl cat ai-defense-manager.service \
  | grep -E '^[[:space:]]*LoadCredential(Encrypted)?=' \
  | sed -E 's/(:[^:]*\/[^:]*)$/:[PATH_REDACTED]/'

echo
echo "--- 2. Credential environment variable ---"
PID="$(systemctl show ai-defense-manager.service -p MainPID --value)"
python3 - "$PID" <<'PY'
import pathlib
import sys

pid = sys.argv[1]
env = pathlib.Path(f"/proc/{pid}/environ").read_bytes().split(b"\0")
for item in env:
    if item.startswith(b"CREDENTIALS_DIRECTORY="):
        print("CREDENTIALS_DIRECTORY is configured")
        print("PATH=" + item.split(b"=", 1)[1].decode(errors="replace"))
        break
else:
    print("CREDENTIALS_DIRECTORY is NOT present")
PY

echo
echo "--- 3. Config credential handling (values redacted) ---"
sed -n '1,45p' app/core/config.py \
  | sed -E \
    -e '/wazuh_relay_token/s/=.*/=[REDACTED]/' \
    -e '/password/s/=.*/=[REDACTED]/' \
    -e '/secret/s/=.*/=[REDACTED]/'

echo
echo "--- 4. Relay credential loading implementation ---"
sed -n '110,155p' app/services/wazuh_relay.py \
  | sed -E \
    -e 's/(token[[:space:]]*=[[:space:]]*).*/\1[REDACTED]/' \
    -e 's/(read_text|read_bytes).*/\1([REDACTED])/'

echo
echo "--- 5. Credential directory and files ---"
find /etc/ai-defense-manager/credentials \
  -maxdepth 1 -type f \
  -printf '%M %u:%g %s bytes %f\n'

echo
echo "--- 6. Current service state ---"
systemctl is-active ai-defense-manager.service
ss -lntp | grep '127.0.0.1:8000' || true

echo
echo "CREDENTIAL_VALUES_DISPLAYED=NO"
echo "CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED=NO"
