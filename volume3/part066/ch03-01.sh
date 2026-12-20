# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 66 — Chapter 3: Building the Verification Mechanism
# Section: 3.1 Creating Three Files
# Run on: VM 230
# Script 1 of chapter 3 in this part

set -euo pipefail

echo "===== VM230: CREATE FSS VERIFICATION FILES ====="

SCRIPT="/usr/local/sbin/ai-defense-fss-verify"
SERVICE="/etc/systemd/system/ai-defense-fss-verify.service"
TIMER="/etc/systemd/system/ai-defense-fss-verify.timer"
JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"
KEY="/root/fss-verification-key-20261124.txt"

echo "--- 1. Preflight ---"
test "$(id -u)" -eq 0
test -d "$JDIR"
test -r "$KEY"
test -x /usr/bin/journalctl
test ! -e "$SCRIPT"
test ! -e "$SERVICE"
test ! -e "$TIMER"

echo "PREFLIGHT=PASS"
echo "TARGET_FILES_ABSENT=YES"
echo "VERIFICATION_KEY_READABLE=YES"

echo
echo "--- 2. Create verification script ---"
install -d -o root -g root -m 0755 /usr/local/sbin

cat > "$SCRIPT" <<'SCRIPT_EOF'
#!/usr/bin/env bash
set -uo pipefail

JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"
KEY_FILE="/root/fss-verification-key-20261124.txt"

PASS_COUNT=0
SKIP_COUNT=0
FAIL_COUNT=0

echo "FSS_VERIFICATION_START=$(date --iso-8601=seconds)"
echo "FSS_VERIFICATION_SCOPE=SYSTEM_JOURNALS_ONLY"

if [[ ! -r "$KEY_FILE" || ! -s "$KEY_FILE" ]]; then
    echo "FATAL=VERIFICATION_KEY_UNAVAILABLE"
    exit 2
fi

if [[ ! -d "$JDIR" ]]; then
    echo "FATAL=JOURNAL_DIRECTORY_UNAVAILABLE"
    exit 2
fi

VERIFY_KEY="$(<"$KEY_FILE")"
if [[ -z "$VERIFY_KEY" ]]; then
    echo "FATAL=VERIFICATION_KEY_EMPTY"
    exit 2
fi

inspect_and_verify() {
    local file="$1"
    local header state flags tags verify_status

    echo
    echo "FILE=$(basename "$file")"

    if ! header="$(/usr/bin/journalctl --header --file="$file" 2>&1)"; then
        echo "RESULT=HEADER_ERROR"
        echo "DETAIL=Unable to read journal header"
        FAIL_COUNT=$((FAIL_COUNT + 1))
        return
    fi

    state="$(printf '%s\n' "$header" | awk -F': ' '/^State:/ {print $2; exit}')"
    flags="$(printf '%s\n' "$header" | awk -F': ' '/^Compatible flags:/ {print $2; exit}')"
    tags="$(printf '%s\n' "$header" | awk -F': ' '/^Tag objects:/ {print $2; exit}')"

    echo "STATE=${state:-UNKNOWN}"
    echo "FLAGS=${flags:-UNKNOWN}"
    echo "TAG_OBJECTS=${tags:-UNKNOWN}"

    if [[ ! "$tags" =~ ^[0-9]+$ ]]; then
        echo "RESULT=HEADER_ERROR"
        echo "DETAIL=Invalid Tag objects field"
        FAIL_COUNT=$((FAIL_COUNT + 1))
        return
    fi

    if [[ " $flags " != *" SEALED "* ||
          " $flags " != *" SEALED_CONTINUOUS "* ||
          "$tags" -eq 0 ]]; then
        echo "RESULT=SKIP_LEGACY_UNSEALED"
        SKIP_COUNT=$((SKIP_COUNT + 1))
        return
    fi

    echo "CRYPTOGRAPHIC_VERIFICATION=START"

    if /usr/bin/journalctl --verify \
        --verify-key="$VERIFY_KEY" \
        --file="$file"; then
        echo "RESULT=VERIFY_PASS"
        PASS_COUNT=$((PASS_COUNT + 1))
    else
        verify_status=$?
        echo "RESULT=VERIFY_FAIL"
        echo "VERIFY_EXIT_STATUS=$verify_status"
        FAIL_COUNT=$((FAIL_COUNT + 1))
    fi
}

while IFS= read -r -d '' file; do
    inspect_and_verify "$file"
done < <(find "$JDIR" -maxdepth 1 -type f -name 'system@*.journal' -print0 | sort -z)

inspect_and_verify "$JDIR/system.journal"

echo
echo "===== FSS VERIFICATION SUMMARY ====="
echo "VERIFY_PASS_COUNT=$PASS_COUNT"
echo "SKIP_LEGACY_COUNT=$SKIP_COUNT"
echo "VERIFY_FAIL_COUNT=$FAIL_COUNT"
echo "FSS_VERIFICATION_END=$(date --iso-8601=seconds)"

if [[ "$FAIL_COUNT" -gt 0 ]]; then
    echo "FSS_VERIFICATION_STATUS=FAIL"
    exit 1
fi

echo "FSS_VERIFICATION_STATUS=PASS"
exit 0
SCRIPT_EOF

chown root:root "$SCRIPT"
chmod 0750 "$SCRIPT"

echo "SCRIPT_CREATED=YES"

echo
echo "--- 3. Create systemd service unit ---"
cat > "$SERVICE" <<'SERVICE_EOF'
[Unit]
Description=AI Defense FSS Journal Cryptographic Verification
Documentation=man:journalctl(1)
After=local-fs.target

[Service]
Type=oneshot
User=root
Group=root
ExecStart=/usr/local/sbin/ai-defense-fss-verify
TimeoutStartSec=5min
UMask=0077

NoNewPrivileges=yes
PrivateTmp=yes
PrivateDevices=yes
PrivateNetwork=yes
ProtectSystem=strict
ProtectHome=read-only
ProtectKernelTunables=yes
ProtectKernelModules=yes
ProtectControlGroups=yes
LockPersonality=yes
MemoryDenyWriteExecute=yes
RestrictSUIDSGID=yes
CapabilityBoundingSet=
SERVICE_EOF

chown root:root "$SERVICE"
chmod 0644 "$SERVICE"

echo "SERVICE_UNIT_CREATED=YES"

echo
echo "--- 4. Create systemd timer unit ---"
cat > "$TIMER" <<'TIMER_EOF'
[Unit]
Description=Periodic AI Defense FSS Journal Verification

[Timer]
OnBootSec=5min
OnUnitActiveSec=15min
AccuracySec=1min
Unit=ai-defense-fss-verify.service

[Install]
WantedBy=timers.target
TIMER_EOF

chown root:root "$TIMER"
chmod 0644 "$TIMER"

echo "TIMER_UNIT_CREATED=YES"

echo
echo "--- 5. File metadata audit ---"
stat -c '%A %U:%G %s %n' "$SCRIPT" "$SERVICE" "$TIMER"

echo
echo "FILES_CREATED=3"
echo "SYSTEMD_DAEMON_RELOAD=NOT_PERFORMED"
echo "TIMER_ENABLED=NO"
echo "SERVICE_STARTED=NO"
echo "PRODUCTION_SERVICE_RESTARTED=NO"
echo "VERIFICATION_KEY_CONTENT_DISPLAYED=NO"
