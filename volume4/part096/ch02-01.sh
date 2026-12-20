# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 96 — Chapter 2: Building the Shadow Environment
# Section: 2.1 Directories
# Run on: VM 230
# Script 1 of chapter 2 in this part

set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

if [ -e "$SHADOW" ]; then
  echo "ABORT: shadow path already exists"
  stat -c '%A %U:%G %n' "$SHADOW"
  exit 1
fi

install -d -o root -g ai-defense -m 0750 "$SHADOW"
install -d -o root -g ai-defense -m 0750 "$SHADOW/app"
install -d -o ai-defense -g ai-defense -m 0700 "$SHADOW/data"

echo "===== CREATED SHADOW DIRECTORIES ====="
stat -c '%A %U:%G %n' "$SHADOW" "$SHADOW/app" "$SHADOW/data"

echo
echo "===== SERVICE USER ACCESS ====="
runuser -u ai-defense -- test -r "$SHADOW/app" \
  && echo "APP_DIR_READABLE: yes"
runuser -u ai-defense -- test -w "$SHADOW/data" \
  && echo "DATA_DIR_WRITABLE: yes"
