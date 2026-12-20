# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 66 — Chapter 1: Deciding Where to Integrate
# Section: 1.2 Application Structure
# Run on: VM 230
# Script 2 of chapter 1 in this part

echo "===== VM230: PRIVILEGED READ-ONLY APPLICATION DISCOVERY ====="

sudo bash <<'ROOT'
APP="/opt/ai-defense-manager"

echo
echo "--- 1. Effective execution identity ---"
id

echo
echo "--- 2. Application directory permissions ---"
namei -l "$APP"
stat -c 'OWNER=%U:%G MODE=%a PATH=%n' \
  "$APP" "$APP/app" "$APP/config" "$APP/data" "$APP/logs" "$APP/tests"

echo
echo "--- 3. Application directory structure ---"
find "$APP" -maxdepth 2 -type d \
  ! -path '*/venv*' \
  ! -path '*/.git*' \
  -printf '%p\n' | sort | head -n 100

echo
echo "--- 4. Application source file names ---"
find "$APP" -maxdepth 3 -type f \
  ! -path '*/venv/*' \
  ! -path '*/.git/*' \
  ! -path '*/__pycache__/*' \
  ! -name '.env' \
  ! -name '*.db' \
  ! -name '*.sqlite*' \
  -printf '%p\n' | sort | head -n 160

echo
echo "--- 5. Audit and scheduler related source file paths ---"
grep -RIlE \
  'journalctl|systemd|scheduler|BackgroundTasks|APScheduler|audit|integrity|verification|security_event|asyncio\.create_task' \
  "$APP" \
  --include='*.py' \
  --exclude-dir=venv \
  --exclude-dir=.git \
  --exclude-dir=__pycache__ \
  2>/dev/null | head -n 100

echo
echo "SOURCE_CONTENT_DISPLAYED=NO"
echo "DATABASE_CONTENT_DISPLAYED=NO"
echo "SECRETS_DISPLAYED=NO"
echo "FILES_MODIFIED=NO"
ROOT
