---
title: "AI自律型サイバー防御システム 構築マニュアル 第3巻"
subtitle: "第66部　FSSの検証を15分ごとに自動で行う"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第66部です。第65部で、FSS で封印した journal を別のホストで確かめました。ここでは、VM 230 で FSS の検証を **15分ごとに自動で**行うようにします。

1. 既存の AI Defense Manager の作りを調べ、検証を組み込む場所を決める
2. どの journal を検証の対象にするかを、ヘッダーで分ける
3. 検証のスクリプト・systemd のサービス・タイマーを作り、1回だけ手で動かす
4. タイマーを有効にし、自動で動いたことを確かめる
5. 検証の結果を Wazuh に知らせられるかを調べる

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root。`aidefense` でログインしたときは `sudo -i` で root になる）

# 第1章　組み込む場所を決める

## 1.1　サービスの作り

> **実行先：VM 230**

```bash
echo "===== VM230: AI DEFENSE MANAGER READ-ONLY ARCHITECTURE DISCOVERY ====="

SERVICE="ai-defense-manager.service"

echo
echo "--- 1. Service runtime properties ---"
systemctl show "$SERVICE" \
  -p LoadState \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p User \
  -p Group \
  -p WorkingDirectory \
  -p FragmentPath \
  -p DropInPaths \
  -p ExecStart \
  -p NRestarts

echo
echo "--- 2. Process identity ---"
PID="$(systemctl show "$SERVICE" -p MainPID --value)"
if [ "$PID" -gt 0 ] 2>/dev/null; then
    ps -o pid,ppid,user,group,lstart,comm -p "$PID"
else
    echo "SERVICE_MAIN_PROCESS_NOT_RUNNING"
fi

echo
echo "--- 3. Listening TCP sockets ---"
ss -ltnp | grep -E '(:8000|:8765|State)' || true

echo
echo "--- 4. Relevant systemd timers ---"
systemctl list-timers --all --no-pager |
  grep -Ei 'NEXT|ai-defense|journal|fss|audit|security' || true

echo
echo "--- 5. FSS-related file metadata ---"
find /root /var/log/journal \
  -maxdepth 3 \
  -type f \
  \( -iname '*fss*' -o -iname '*journal*verify*' \) \
  -printf '%u:%g %m %s %p\n' 2>/dev/null |
  head -n 60

echo
echo "DISCOVERY_MODE=READ_ONLY"
echo "SERVICE_RESTARTED=NO"
echo "CONFIGURATION_MODIFIED=NO"
echo "SECRET_CONTENT_DISPLAYED=NO"
```

AI Defense Manager は動いていて（再起動 0）、FastAPI は `127.0.0.1:8000` だけで待ち受け、FSS に関係する systemd のタイマーはありませんでした。

## 1.2　アプリケーションの作り

root で実行します（`aidefense` だと `app`・`config`・`data` などが読めません）。

> **実行先：VM 230**

```bash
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
```

`app/services/` に Wazuh との連携・分析の履歴などのサービスが、`app/api/` に Wazuh・分析の API がありましたが、スケジューラーや FSS を検証するモジュールはありませんでした。

## 1.3　サービスの安全の設定

> **実行先：VM 230**

```bash
echo "===== VM230: SERVICE SECURITY AND MODULE INTERFACE AUDIT ====="

APP="/opt/ai-defense-manager"

echo
echo "--- 1. Existing service security properties ---"
systemctl show ai-defense-manager.service \
  -p User \
  -p Group \
  -p NoNewPrivileges \
  -p ProtectSystem \
  -p ProtectHome \
  -p PrivateTmp \
  -p PrivateDevices \
  -p CapabilityBoundingSet \
  -p ReadOnlyPaths \
  -p ReadWritePaths \
  -p RestrictAddressFamilies \
  -p IPAddressDeny \
  -p DynamicUser \
  -p UMask

echo
echo "--- 2. Application module interfaces (definitions only) ---"
for f in \
  "$APP/app/main.py" \
  "$APP/app/services/analysis_history.py" \
  "$APP/app/services/wazuh_relay.py" \
  "$APP/app/api/wazuh.py" \
  "$APP/app/api/analysis.py"; do
    if [ -f "$f" ]; then
        echo
        echo "FILE=$f"
        grep -nE '^(async[[:space:]]+)?def[[:space:]]|^class[[:space:]]' "$f" |
          head -n 100 || true
    fi
done

echo
echo "--- 3. Service and application file ownership ---"
stat -c 'OWNER=%U:%G MODE=%a PATH=%n' \
  "$APP/app" \
  "$APP/app/main.py" \
  "$APP/app/services" \
  "$APP/app/services/analysis_history.py" \
  "$APP/app/services/wazuh_relay.py" \
  /etc/systemd/system/ai-defense-manager.service

echo
echo "SOURCE_CODE_CONTENT_DISPLAYED=NO"
echo "DATABASE_ACCESSED=NO"
echo "SERVICE_STATE_CHANGED=NO"
echo "FILES_MODIFIED=NO"
```

既存の API は `ProtectSystem=strict`・`ProtectHome=yes`・`RestrictAddressFamilies=AF_INET` で強く隔離されています。FSS の検証の鍵と journal は root 専用なので、`ai-defense` のユーザーに権限を足すことはしません。そこで、**既存の FastAPI のサービスには組み込まず、root で読み取りだけを行う別の検証のサービスと、systemd のタイマー**にします。

# 第2章　検証の対象を決める

## 2.1　journal のファイル

> **実行先：VM 230**

```bash
echo "===== VM230: FSS AUTOMATION TARGET DISCOVERY ====="

JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"

echo
echo "--- 1. Journal directory metadata ---"
stat -c 'OWNER=%U:%G MODE=%a PATH=%n' "$JDIR"

echo
echo "--- 2. Archived system journal inventory ---"
find "$JDIR" -maxdepth 1 -type f \
  -name 'system@*.journal' \
  -printf 'OWNER=%u:%g MODE=%m SIZE=%s FILE=%f\n' |
  sort

echo
echo "--- 3. Current system journal metadata ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s PATH=%n' \
  "$JDIR/system.journal"

echo
echo "--- 4. Existing systemd timer inventory ---"
systemctl list-timers --all --no-pager

echo
echo "--- 5. Existing custom systemd unit inventory ---"
systemctl list-unit-files --type=service --no-pager |
  grep -Ei 'ai-defense|fss|journal|audit' || true

echo
echo "JOURNAL_CONTENT_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
echo "DATABASE_ACCESSED=NO"
echo "SECRETS_DISPLAYED=NO"
```

system の journal のアーカイブが14個と、いまの journal がありました。

## 2.2　ヘッダーで分ける

> **実行先：VM 230**

```bash
echo "===== VM230: ALL JOURNAL ARCHIVE FSS HEADER CLASSIFICATION ====="

JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"

inspect_journal() {
    FILE="$1"
    HEADER="$(journalctl --header --file="$FILE" 2>&1)"
    STATE="$(printf '%s\n' "$HEADER" | awk -F': ' '/^State:/ {print $2; exit}')"
    FLAGS="$(printf '%s\n' "$HEADER" | awk -F': ' '/^Compatible flags:/ {print $2; exit}')"
    TAGS="$(printf '%s\n' "$HEADER" | awk -F': ' '/^Tag objects:/ {print $2; exit}')"

    printf 'FILE=%s\n' "$(basename "$FILE")"
    printf 'STATE=%s\n' "${STATE:-UNKNOWN}"
    printf 'FLAGS=%s\n' "${FLAGS:-UNKNOWN}"
    printf 'TAG_OBJECTS=%s\n' "${TAGS:-UNKNOWN}"
    echo
}

echo
echo "--- 1. Archived system journals ---"
while IFS= read -r -d '' FILE; do
    inspect_journal "$FILE"
done < <(find "$JDIR" -maxdepth 1 -type f -name 'system@*.journal' -print0 | sort -z)

echo "--- 2. Current system journal ---"
inspect_journal "$JDIR/system.journal"

echo "HEADER_CLASSIFICATION_ONLY=YES"
echo "JOURNAL_CONTENT_READ=NO"
echo "FILES_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
echo "KEY_CONTENT_DISPLAYED=NO"
```

| 分類 | 数 | 自動の処理 |
|---|---:|---|
| FSS で封印したアーカイブ | 1 | 暗号の上で確かめる |
| FSS を入れる前の古いアーカイブ | 13 | 対象外として記録する（`SKIP`） |
| いまの system journal | 1 | 暗号の上で確かめる |

古いアーカイブ（`Tag objects` 0）は、`--verify-key` でもふつうの整合性の検査で `PASS` になり得るので、「検証の失敗」とも「FSS の合格」とも扱わず、`SKIP` にします。

## 2.3　いまの journal を基準として確かめる

> **実行先：VM 230**

```bash
echo "===== VM230: CURRENT SYSTEM JOURNAL FSS CRYPTOGRAPHIC BASELINE ====="

JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"
CURRENT="$JDIR/system.journal"
KEY="/root/fss-verification-key-20261124.txt"

echo
echo "--- 1. Confirm current journal FSS header ---"
journalctl --header --file="$CURRENT" |
  grep -E '^(State|Compatible flags|Tag objects):'

echo
echo "--- 2. Verify current journal with FSS key ---"
journalctl --verify \
  --verify-key="$(cat "$KEY")" \
  --file="$CURRENT"
VERIFY_STATUS=$?

echo
echo "CURRENT_JOURNAL_VERIFY_EXIT_STATUS=$VERIFY_STATUS"

if [ "$VERIFY_STATUS" -eq 0 ]; then
    echo "CURRENT_JOURNAL_FSS_BASELINE=PASS"
else
    echo "CURRENT_JOURNAL_FSS_BASELINE=FAIL"
fi

echo
echo "CURRENT_JOURNAL_MODIFIED=NO"
echo "JOURNAL_ROTATED=NO"
echo "SERVICES_RESTARTED=NO"
echo "KEY_CONTENT_DISPLAYED=NO"

exit "$VERIFY_STATUS"
```

いまの journal は `ONLINE`・`SEALED`・`SEALED_CONTINUOUS`・`Tag objects` 8 で、検証は `PASS`（終了コード `0`）でした。「final 5min … entries not sealed」は、動いている journal の最後のまだ封印していない部分で、ふつうのことです。

# 第3章　検証の仕組みを作る

## 3.1　3つのファイルを作る

| ファイル | 内容 |
|---|---|
| `/usr/local/sbin/ai-defense-fss-verify` | 検証のスクリプト（`root:root`・`0750`） |
| `/etc/systemd/system/ai-defense-fss-verify.service` | oneshot のサービス、読み取りだけのサンドボックス（`0644`） |
| `/etc/systemd/system/ai-defense-fss-verify.timer` | 起動の5分後と、そのあと15分ごと（`0644`） |

対象は、ヘッダーに `SEALED` と `SEALED_CONTINUOUS` があり、`Tag objects` が1以上の system journal に限ります。同じパスにファイルがあれば、上書きせずに止まります。この段階では、`daemon-reload`・サービスの実行・タイマーの有効化はしません。

> **実行先：VM 230**

```bash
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
```

> **注意：** このスクリプトは root で実行しないと、最初の確認で止まります（3つのファイルは作られません）。`aidefense` でログインしているときは、次で root になってから実行します。

```bash
sudo -i
```

## 3.2　静的な点検

> **実行先：VM 230**

```bash
echo "===== VM230: FSS VERIFIER STATIC SECURITY AUDIT ====="

SCRIPT="/usr/local/sbin/ai-defense-fss-verify"
SERVICE="/etc/systemd/system/ai-defense-fss-verify.service"
TIMER="/etc/systemd/system/ai-defense-fss-verify.timer"

echo
echo "--- 1. Verification script source ---"
nl -ba "$SCRIPT"

echo
echo "--- 2. Shell syntax validation ---"
bash -n "$SCRIPT"
echo "SCRIPT_SYNTAX_STATUS=$?"

echo
echo "--- 3. systemd unit syntax validation ---"
systemd-analyze verify "$SERVICE" "$TIMER"
echo "SYSTEMD_UNIT_VERIFY_STATUS=$?"

echo
echo "--- 4. File ownership and permissions ---"
stat -c '%A %a %U:%G %n' "$SCRIPT" "$SERVICE" "$TIMER" \
  /root/fss-verification-key-20261124.txt \
  /var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169

echo
echo "--- 5. Timer and service runtime state ---"
systemctl is-enabled ai-defense-fss-verify.timer 2>&1 || true
systemctl is-active ai-defense-fss-verify.timer 2>&1 || true
systemctl is-active ai-defense-fss-verify.service 2>&1 || true

echo
echo "STATIC_AUDIT_ONLY=YES"
echo "VERIFICATION_SCRIPT_EXECUTED=NO"
echo "SYSTEMD_DAEMON_RELOAD=NO"
echo "FILES_MODIFIED=NO"
echo "KEY_CONTENT_DISPLAYED=NO"
```

| 検査 | 結果 |
|---|---|
| Bash の構文 | 合格 |
| systemd のユニットの構文 | 合格 |
| ファイルの所有者・権限 | 合格 |
| 検証の鍵を root だけが読む | 合格 |
| タイマー・サービス | `disabled`・`inactive`／`inactive` |
| 既存のサービスへの変更 | なし |

`--verify-key` に渡す値は、公開してよい側の検証の鍵で、秘密の封印の鍵ではありません。ただし、プロセスの引数に検証の鍵が現れることがあります。

## 3.3　登録して1回だけ手で動かす

タイマーは有効にしません。

> **実行先：VM 230**

```bash
echo "===== VM230: REGISTER AND MANUAL FSS VERIFICATION TEST ====="

echo
echo "--- 1. Register systemd unit definitions ---"
systemctl daemon-reload
DAEMON_RELOAD_STATUS=$?
echo "DAEMON_RELOAD_EXIT_STATUS=$DAEMON_RELOAD_STATUS"

if [ "$DAEMON_RELOAD_STATUS" -ne 0 ]; then
    echo "SYSTEMD_REGISTRATION=FAIL"
    exit "$DAEMON_RELOAD_STATUS"
fi

echo
echo "--- 2. Confirm unit definitions are recognized ---"
systemctl show ai-defense-fss-verify.service \
  -p LoadState -p FragmentPath -p User -p ProtectSystem -p ProtectHome

systemctl show ai-defense-fss-verify.timer \
  -p LoadState -p FragmentPath -p Unit -p ActiveState

echo
echo "--- 3. Run verification service once ---"
systemctl start ai-defense-fss-verify.service
SERVICE_START_STATUS=$?
echo "SERVICE_START_COMMAND_EXIT_STATUS=$SERVICE_START_STATUS"

echo
echo "--- 4. Service execution result ---"
systemctl show ai-defense-fss-verify.service \
  -p ActiveState -p SubState -p Result -p ExecMainCode -p ExecMainStatus

echo
echo "--- 5. Verification journal output ---"
journalctl -u ai-defense-fss-verify.service \
  --no-pager -o cat -n 100

echo
echo "--- 6. Confirm timer remains disabled and inactive ---"
systemctl is-enabled ai-defense-fss-verify.timer 2>&1 || true
systemctl is-active ai-defense-fss-verify.timer 2>&1 || true

echo
echo "TIMER_ENABLE_REQUESTED=NO"
echo "TIMER_START_REQUESTED=NO"
echo "AI_DEFENSE_MANAGER_RESTARTED=NO"
echo "VERIFICATION_KEY_CONTENT_DISPLAYED=NO"
```

| 結果 | 数 |
|---|---:|
| 暗号の上の検証 `PASS` | 2（封印したアーカイブ・いまの journal） |
| 古いアーカイブ `SKIP` | 13 |
| 検証の失敗 | 0 |

サービスは終了コード `0`、systemd の結果は `success` でした。systemd のサンドボックスの中から、root 専用の鍵と journal を読んで検証できています。

# 第4章　タイマーを有効にする

## 4.1　有効にする

> **実行先：VM 230**

```bash
echo "===== VM230: ENABLE PERIODIC FSS VERIFICATION TIMER ====="

echo
echo "--- 1. Enable timer ---"
systemctl enable ai-defense-fss-verify.timer
ENABLE_STATUS=$?
echo "TIMER_ENABLE_EXIT_STATUS=$ENABLE_STATUS"

if [ "$ENABLE_STATUS" -ne 0 ]; then
    exit "$ENABLE_STATUS"
fi

echo
echo "--- 2. Start timer ---"
systemctl start ai-defense-fss-verify.timer
START_STATUS=$?
echo "TIMER_START_EXIT_STATUS=$START_STATUS"

if [ "$START_STATUS" -ne 0 ]; then
    exit "$START_STATUS"
fi

echo
echo "--- 3. Timer status ---"
systemctl status ai-defense-fss-verify.timer --no-pager

echo
echo "--- 4. Scheduled execution ---"
systemctl list-timers ai-defense-fss-verify.timer --all --no-pager

echo
echo "--- 5. Enabled and active state ---"
systemctl is-enabled ai-defense-fss-verify.timer
systemctl is-active ai-defense-fss-verify.timer

echo
echo "--- 6. Existing AI Defense Manager health ---"
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts

echo
echo "FSS_TIMER_ENABLED=YES"
echo "FSS_TIMER_STARTED=YES"
echo "AI_DEFENSE_MANAGER_RESTARTED=NO"
echo "VERIFICATION_KEY_CONTENT_DISPLAYED=NO"
```

中で行っているのは次の2つです。

```bash
systemctl enable ai-defense-fss-verify.timer
systemctl start ai-defense-fss-verify.timer
```

タイマーは `enabled`・`active` になりました。既存の `ai-defense-manager.service` も `active (running)`、PID `2340`、再起動 0 のままです。直後の表示は `Trigger: n/a`・`NEXT: -` でした。

## 4.2　自動で動いたかを確かめる

> **実行先：VM 230**

```bash
echo "===== VM230: FSS TIMER FIRST ACTIVATION AUDIT ====="

echo
echo "--- 1. Timer scheduling properties ---"
systemctl show ai-defense-fss-verify.timer \
  -p ActiveState -p SubState -p LastTriggerUSec \
  -p NextElapseUSecRealtime -p NextElapseUSecMonotonic \
  -p TimersCalendar -p TimersMonotonic

echo
echo "--- 2. Verification service state ---"
systemctl show ai-defense-fss-verify.service \
  -p ActiveState -p SubState -p Result \
  -p ExecMainCode -p ExecMainStatus -p ExecMainStartTimestamp \
  -p ExecMainExitTimestamp

echo
echo "--- 3. Recent timer and service journal ---"
journalctl \
  -u ai-defense-fss-verify.timer \
  -u ai-defense-fss-verify.service \
  --since "10 minutes ago" \
  --no-pager -o short-iso

echo
echo "--- 4. Timer listing ---"
systemctl list-timers ai-defense-fss-verify.timer --all --no-pager

echo
echo "READ_ONLY_AUDIT=YES"
echo "TIMER_CONFIGURATION_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
```

| 項目 | 結果 |
|---|---:|
| 自動で動いた時刻 | 03:45:58 UTC（タイマーを起動した直後） |
| 暗号の上の検証 `PASS` | 2 |
| 古いアーカイブ `SKIP` | 13 |
| 検証の失敗 | 0 |
| サービスの終了 | `0`（`Result=success`） |
| タイマー | `active (waiting)`、次は約14分後 |

`OnBootSec=5min` の条件はすでに過ぎていたので、タイマーを起動したときに最初の実行が行われ、そのあと15分ごとに動きます。`ExecMainCode=1` はプロセスがふつうに終わったという意味で、終了のステータスは `ExecMainStatus=0` です。

# 第5章　Wazuh に知らせられるか

検証が失敗した（`VERIFY_FAIL`・`HEADER_ERROR`・`FATAL`）ことを Wazuh で見つけられるかを、読み取りだけで調べます。

> **実行先：VM 230**

```bash
echo "===== VM230: WAZUH AGENT AND JOURNAL INTEGRATION DISCOVERY ====="

echo
echo "--- 1. Wazuh agent package ---"
dpkg-query -W -f='${Status} ${Version}\n' wazuh-agent 2>&1 || true

echo
echo "--- 2. Wazuh agent service state ---"
systemctl show wazuh-agent.service \
  -p LoadState -p ActiveState -p SubState \
  -p MainPID -p NRestarts -p FragmentPath 2>&1

echo
echo "--- 3. Wazuh agent process ---"
pgrep -a -f 'wazuh-agentd|wazuh-logcollector|wazuh-modulesd' \
  || echo "NO_WAZUH_AGENT_PROCESS_FOUND"

echo
echo "--- 4. Wazuh configuration file metadata ---"
if [ -f /var/ossec/etc/ossec.conf ]; then
    stat -c '%A %a %U:%G %s %n' /var/ossec/etc/ossec.conf
    echo "WAZUH_CONFIG_EXISTS=YES"
else
    echo "WAZUH_CONFIG_EXISTS=NO"
fi

echo
echo "--- 5. Existing localfile collection configuration ---"
if [ -f /var/ossec/etc/ossec.conf ]; then
    awk '
      /<localfile>/ { inside=1; print; next }
      inside { 
        if ($0 ~ /<location>|<\/location>|<log_format>|<\/log_format>|<query>|<\/query>/)
          print
        if (/<\/localfile>/) { print; inside=0 }
      }
    ' /var/ossec/etc/ossec.conf
fi

echo
echo "--- 6. Wazuh journal/log collector related configuration references ---"
if [ -d /var/ossec/etc ]; then
    grep -RIlE 'journald|journalctl|/var/log/journal|ai-defense-fss' \
      /var/ossec/etc 2>/dev/null \
      | head -30 || true
fi

echo
echo "--- 7. Existing FSS verifier timer and service ---"
systemctl is-enabled ai-defense-fss-verify.timer 2>&1 || true
systemctl is-active ai-defense-fss-verify.timer 2>&1 || true
systemctl show ai-defense-fss-verify.service \
  -p Result -p ExecMainStatus -p ActiveState

echo
echo "READ_ONLY_DISCOVERY=YES"
echo "WAZUH_CONFIG_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
echo "SECRETS_DISPLAYED=NO"
```

| 調べたこと | 結果 |
|---|---|
| `wazuh-agent` のパッケージ | 入っていない |
| エージェントのサービス・プロセス | 無い |
| `ossec.conf` | 無い |
| journald を集める設定 | 無い |
| FSS の検証のタイマー | 有効で動いている |

VM 230 には Wazuh のエージェントが無く、FSS の検証の結果を Wazuh Manager（VM 220）に送る仕組みはまだありません。検証の機能の問題ではなく、連携の経路がまだ無いという状態です。

# おわりに

第66部で、FSS の検証を15分ごとに自動で行うようにしました。

| 項目 | 結果 |
|---|---|
| 検証のスクリプト | `/usr/local/sbin/ai-defense-fss-verify`（`0750`） |
| サービス・タイマー | `ai-defense-fss-verify.service`（oneshot、読み取りだけ）・`.timer`（起動の5分後、そのあと15分ごと） |
| 対象 | `SEALED`・`SEALED_CONTINUOUS`・`Tag objects` 1以上の system journal（古いものは `SKIP`） |
| 結果 | `PASS` 2・`SKIP` 13・失敗 0（手で1回、自動で1回） |
| Wazuh への連携 | VM 230 にエージェントが無く、まだ無い |

次の第67部では、連携の前に VM 220 の Wazuh Manager の側を調べます。そこで、Wazuh のローカルのルールのファイルに問題が見つかります。
