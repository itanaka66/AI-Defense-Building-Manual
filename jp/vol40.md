---
title: "AI自律型サイバー防御システム 構築マニュアル 第2巻"
subtitle: "第40部　PostgreSQLの論理バックアップを完成させる"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第40部です。第39部で、PostgreSQL の論理バックアップのスクリプト `/usr/local/sbin/pg-logical-backup.sh` を置き、週次・月次の世代に使うハードリンクが NFS で作れるかを試すところまで進みました。ここでは次のことを行います。

1. ハードリンクの試験の結果を確かめる
2. スクリプトを静的に確かめ、systemd のサービスとタイマーを**無効のまま**登録する
3. 初めてのバックアップを手で実行し、ファイルの権限・チェックサム・ダンプの形式を確かめる
4. 途中で失敗しても再実行で直せるように、スクリプトを安全な版に置き換える
5. 毎日 02:00 のタイマーを有効にする

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **pve**：Proxmox のホスト（root）

# 第1章　ハードリンクの試験の結果

第39部の最後の試験（NFS の上に一時ファイルを2つ作り、同じ inode になるかを確かめて消す）の結果は次のとおりでした。

| 確かめたこと | 結果 |
|---|---|
| マウント | `192.168.0.254:/mnt/backup nfs`、`MOUNT_CHECK=PASS` |
| ハードリンク | 2つのファイルが `inode=5 links=2`、`HARDLINK_TEST=PASS` |
| 後片付け | `CLEANUP=PASS` |

TrueNAS の NFS の上でハードリンクが使えるので、日次・週次・月次の世代を同じデータの実体で持つ方式のまま進めます。テストのファイルは消えています。

# 第2章　スクリプトを確かめ、ユニットを登録する

## 2.1　構文と権限

> **実行先：pve**

```bash
echo "===== SCRIPT CONTENT ====="
nl -ba /usr/local/sbin/pg-logical-backup.sh

echo
echo "===== SHELLCHECK AVAILABILITY ====="
if command -v shellcheck >/dev/null 2>&1; then
  shellcheck /usr/local/sbin/pg-logical-backup.sh
  echo "SHELLCHECK_EXIT=$?"
else
  echo "SHELLCHECK_NOT_INSTALLED"
fi

echo
echo "===== SCRIPT SYNTAX ====="
bash -n /usr/local/sbin/pg-logical-backup.sh
echo "BASH_SYNTAX_EXIT=$?"

echo
echo "===== SCRIPT PERMISSIONS ====="
stat -c '%A %U:%G %n' /usr/local/sbin/pg-logical-backup.sh
```

結果は `BASH_SYNTAX_EXIT=0`、権限は `-rwx------ root:root` でした。ShellCheck は入っていませんでしたが、ここでは入れません。

## 2.2　02:00 の時刻の書き方を確かめる

> **実行先：pve**

```bash
echo "===== BACKUP TARGET AND DATABASE DUMP ====="
grep -n -E '^(CTID|MOUNT|BASE|DAILY|WEEKLY|MONTHLY|STAGING|LOCK)=|pct exec|pg_dump|pg_dumpall|database-list|extensions.tsv|SHA256SUMS' \
  /usr/local/sbin/pg-logical-backup.sh

echo
echo "===== PUBLISH AND RETENTION LOGIC ====="
grep -n -A35 -B5 -E 'Publish daily|prune_generations|rm -rf' \
  /usr/local/sbin/pg-logical-backup.sh

echo
echo "===== SYSTEMD SCHEDULE VALIDATION ====="
systemd-analyze calendar '*-*-* 02:00:00'
```

`Normalized form: *-*-* 02:00:00`、次の実行は `Mon 2026-11-23 02:00:00 JST` と表示されました。

## 2.3　保存・削除の処理を読む

> **実行先：pve**

```bash
echo "===== BACKUP TARGET AND DUMP COMMANDS ====="
grep -n -E '^(CTID|MOUNT|BASE|DAILY|WEEKLY|MONTHLY|STAGING|LOCK)=|pct exec|pg_dump|pg_dumpall|database-list|extensions.tsv|SHA256SUMS' \
  /usr/local/sbin/pg-logical-backup.sh

echo
echo "===== PUBLISH AND DELETE OPERATIONS ====="
grep -n -A35 -B5 -E 'Publish daily|prune_generations|rm -rf' \
  /usr/local/sbin/pg-logical-backup.sh
```

出力から次のことを確かめました。

- バックアップの対象は LXC 109 だけ
- グローバルオブジェクト（ロールなど）と、データベースごとのダンプを保存する
- チェックサムを作って確かめたあとで、正式な日次の保存先に移す
- 削除の対象は、日次・週次・月次それぞれの世代のディレクトリの中だけ

## 2.4　サービスとタイマーを無効のまま登録する

ここではスクリプトを実行せず、タイマーも有効にしません。

> **実行先：pve**

```bash
cat > /etc/systemd/system/pg-logical-backup.service <<'EOF'
[Unit]
Description=PostgreSQL logical backup from LXC 109 to TrueNAS
Wants=network-online.target
After=network-online.target mnt-pve-backup.mount
Requires=mnt-pve-backup.mount

[Service]
Type=oneshot
User=root
Group=root
UMask=0077
ExecStart=/usr/local/sbin/pg-logical-backup.sh
TimeoutStartSec=3h
EOF

cat > /etc/systemd/system/pg-logical-backup.timer <<'EOF'
[Unit]
Description=Daily PostgreSQL logical backup at 02:00 JST

[Timer]
OnCalendar=*-*-* 02:00:00
Persistent=false
Unit=pg-logical-backup.service

[Install]
WantedBy=timers.target
EOF

echo "===== SYSTEMD UNIT SYNTAX CHECK ====="
systemd-analyze verify \
  /etc/systemd/system/pg-logical-backup.service \
  /etc/systemd/system/pg-logical-backup.timer
echo "VERIFY_EXIT=$?"

echo
echo "===== SYSTEMD DAEMON RELOAD ====="
systemctl daemon-reload
echo "DAEMON_RELOAD_EXIT=$?"

echo
echo "===== TIMER ENABLEMENT STATE ====="
systemctl is-enabled pg-logical-backup.timer 2>&1
echo "TIMER_ACTIVE_STATE:"
systemctl is-active pg-logical-backup.timer 2>&1
```

`systemd-analyze verify` と `daemon-reload` は `0`、タイマーは `disabled`・`inactive` でした。

## 2.5　登録した内容を確かめる

> **実行先：pve**

```bash
echo "===== SERVICE UNIT ====="
systemctl cat pg-logical-backup.service

echo
echo "===== TIMER UNIT ====="
systemctl cat pg-logical-backup.timer

echo
echo "===== TIMER STATUS ====="
systemctl status pg-logical-backup.timer --no-pager

echo
echo "===== TIMER LIST ====="
systemctl list-timers --all pg-logical-backup.timer

echo
echo "===== SERVICE EXECUTION STATE ====="
systemctl show pg-logical-backup.service \
  -p ActiveState -p SubState -p Result -p ExecMainStartTimestamp
```

サービスの `Result=success`・`ExecMainStartTimestamp` は空（まだ一度も動いていない）、タイマーは `0 timers listed.` でした。`preset: enabled` と表示されますが、これは systemd の既定の推奨の値で、いまの `disabled` を変えるものではありません。

# 第3章　初めてのバックアップ

## 3.1　手で実行する

タイマーは無効のままで、サービスを1回だけ起動します。PostgreSQL のサービスは止めません。

> **実行先：pve**

```bash
echo "===== START FIRST POSTGRESQL LOGICAL BACKUP ====="
systemctl start pg-logical-backup.service
echo "BACKUP_START_EXIT=$?"

echo
echo "===== SERVICE RESULT ====="
systemctl show pg-logical-backup.service \
  -p ActiveState -p SubState -p Result \
  -p ExecMainStartTimestamp -p ExecMainExitTimestamp

echo
echo "===== BACKUP LOG ====="
journalctl -u pg-logical-backup.service -n 100 --no-pager

echo
echo "===== TIMER REMAINS DISABLED ====="
systemctl is-enabled pg-logical-backup.timer 2>&1
systemctl is-active pg-logical-backup.timer 2>&1
```

ログで、17個のデータベースのダンプとグローバルオブジェクトの保存が終わり、SHA-256 のチェックサムがすべて `OK` になったことを確かめました。かかった時間は約1分です。保存先は次の2つです。

- 日次：`/mnt/pve/backup/postgresql/daily/2026-11-22`
- 週次：`/mnt/pve/backup/postgresql/weekly/2026-W47`

11月22日は日曜日なので、週次の世代も作られています。

## 3.2　保存したファイルを確かめる

ファイルを読むだけです。復元や DB への書き込みはしません。

> **実行先：pve**

```bash
BACKUP="/mnt/pve/backup/postgresql/daily/2026-11-22"
WEEKLY="/mnt/pve/backup/postgresql/weekly/2026-W47"

echo "===== BACKUP FILE PERMISSIONS ====="
find "$BACKUP" -maxdepth 1 -type f -printf '%M %u:%g %s %f\n' | sort

echo
echo "===== SHA256 VERIFICATION ====="
(
  cd "$BACKUP" && sha256sum -c SHA256SUMS
)
echo "SHA256_EXIT=$?"

echo
echo "===== DATABASE DUMP READABILITY ====="
for file in "$BACKUP"/*.dump; do
  name=$(basename "$file")
  if pct exec 109 -- runuser -u postgres -- pg_restore --list < "$file" >/dev/null 2>&1; then
    echo "RESTORE_LIST_OK: $name"
  else
    echo "RESTORE_LIST_FAILED: $name"
  fi
done

echo
echo "===== DATABASE DUMP COUNT ====="
find "$BACKUP" -maxdepth 1 -type f -name '*.dump' | wc -l

echo
echo "===== WEEKLY HARDLINK CHECK ====="
stat -c '%i %h %n' "$BACKUP/globals.sql" "$WEEKLY/globals.sql"

echo
echo "===== TIMER STATE ====="
systemctl is-enabled pg-logical-backup.timer 2>&1
systemctl is-active pg-logical-backup.timer 2>&1
```

| 確かめたこと | 結果 |
|---|---|
| ファイルの権限 | すべて `root:root`、`600` |
| SHA256 のチェックサム | 21項目すべて `OK` |
| `pg_restore --list` | 17個のデータベースすべて成功 |
| ダンプの数 | 17 |
| daily と weekly のハードリンク | inode が同じ、リンクの数は2 |
| タイマー | `disabled`・`inactive` |

`pg_restore --list` がすべて成功したので、ファイルがあるだけでなく、PostgreSQL のカスタム形式のダンプとして読めることもわかりました。

## 3.3　世代のディレクトリを確かめる

> **実行先：pve**

```bash
BASE="/mnt/pve/backup/postgresql"

echo "===== DAILY GENERATIONS ====="
find "$BASE/daily" -mindepth 1 -maxdepth 1 -printf '%f  %y\n' | sort

echo
echo "===== WEEKLY GENERATIONS ====="
find "$BASE/weekly" -mindepth 1 -maxdepth 1 -printf '%f  %y\n' | sort

echo
echo "===== MONTHLY GENERATIONS ====="
find "$BASE/monthly" -mindepth 1 -maxdepth 1 -printf '%f  %y\n' | sort

echo
echo "===== STAGING CONTENTS ====="
find "$BASE/.staging" -mindepth 1 -maxdepth 2 -printf '%y %p\n' 2>/dev/null

echo
echo "===== BACKUP ROOT FILESYSTEM ====="
findmnt -T "$BASE" -o TARGET,SOURCE,FSTYPE,OPTIONS
```

daily は `2026-11-22`、weekly は `2026-W47`、monthly は無し（毎月1日に作るので正しい）、staging は空でした。

# 第4章　スクリプトを安全な版にする

## 4.1　直したい点

スクリプトを読み直して、定期の実行を始める前に直したい点が2つ見つかりました。

1. 週次・月次の世代を `cp -al` で作る途中で失敗すると、不完全なディレクトリが残る。次の実行ではディレクトリがあるだけで「作成済み」と判断してしまう
2. 日次の世代がすでにあると処理を終えるので、日次を作ったあとで週次・月次が失敗した場合、同じ日に再実行しても週次・月次を直せない

そこで次のように直します。

- 週次・月次は一時ディレクトリに作り、確かめてから `mv -T` で公開する
- 失敗したときは一時ディレクトリを消す
- 日次がすでにあるときは、SHA256 を確かめたうえでそれを使い、足りない週次・月次を作る
- 世代を消すときに、ディレクトリの名前と消す先を確かめる
- いまあるバックアップ・所有者・権限・世代の数は変えない

> **注意：** スクリプトの中の `cp -al "$FINAL" "$WEEKLY/$WEEK"` のような行は、スクリプトの中の変数を使った処理の例です。シェルで直接打つと、変数が空なので `cp: cannot stat ''` になります（バックアップは変わりません）。

## 4.2　置き換える

元のスクリプトを `/root/pg-logical-backup.sh.before-safety-fix-20261122` に保存し、新しい版を構文の検査をしてから置き換えます。バックアップの処理は実行せず、タイマーも有効にしません。

> **実行先：pve**

```bash
SCRIPT="/usr/local/sbin/pg-logical-backup.sh"
NEW="/root/pg-logical-backup.sh.new"
BACKUP="/root/pg-logical-backup.sh.before-safety-fix-20261122"

echo "===== 1. PRESERVE CURRENT SCRIPT ====="
if [ -e "$BACKUP" ]; then
  echo "ABORT: backup copy already exists: $BACKUP"
else
  cp -a "$SCRIPT" "$BACKUP"
  echo "SCRIPT_BACKUP_EXIT=$?"
fi

if [ -f "$BACKUP" ]; then
  cat > "$NEW" <<'SCRIPT_EOF'
#!/bin/bash

# PostgreSQL logical backup for LXC 109
# Run as root on Proxmox host.

PATH=/usr/sbin:/usr/bin:/sbin:/bin
export PATH
umask 077

CTID=109
MOUNT=/mnt/pve/backup
BASE="$MOUNT/postgresql"
DAILY="$BASE/daily"
WEEKLY="$BASE/weekly"
MONTHLY="$BASE/monthly"
STAGING="$BASE/.staging"
LOCK=/run/lock/pg-logical-backup.lock

log() {
    printf '%s %s\n' "$(date '+%F %T %Z')" "$*"
}

fail() {
    log "ERROR: $*"
    exit 1
}

verify_backup_dir() {
    local dir="$1"

    [ -d "$dir" ] && [ ! -L "$dir" ] ||
        return 1
    [ -f "$dir/SHA256SUMS" ] && [ ! -L "$dir/SHA256SUMS" ] ||
        return 1

    (
        cd "$dir" &&
        sha256sum --status -c SHA256SUMS
    )
}

# Prevent concurrent runs.
exec 9>"$LOCK" || fail "Cannot open lock file"
flock -n 9 || fail "Another backup process is running"

# Confirm the expected NFS mount is active.
mountpoint -q "$MOUNT" || fail "Backup mount is unavailable"
findmnt -rn -T "$MOUNT" -o SOURCE,FSTYPE |
    grep -Fqx '192.168.0.254:/mnt/backup nfs' ||
    fail "Unexpected backup filesystem"

# Confirm the container is running.
pct status "$CTID" | grep -q 'status: running' ||
    fail "LXC $CTID is not running"

# Prepare directories.
for dir in "$DAILY" "$WEEKLY" "$MONTHLY" "$STAGING"; do
    mkdir -p "$dir" || fail "Cannot create $dir"
    [ -d "$dir" ] && [ ! -L "$dir" ] ||
        fail "Backup directory is not a real directory: $dir"
    chmod 700 "$dir" || fail "Cannot secure $dir"
done

DATE=$(date '+%F')
WEEK=$(date '+%G-W%V')
MONTH=$(date '+%Y-%m')
DAY=$(date '+%d')

FINAL="$DAILY/$DATE"
WORK=""
ACTIVE_TMP=""

cleanup() {
    if [ -n "$WORK" ] &&
       [[ "$WORK" == "$STAGING/"* ]] &&
       [ -d "$WORK" ] && [ ! -L "$WORK" ]; then
        rm -rf -- "$WORK"
    fi

    if [ -n "$ACTIVE_TMP" ] &&
       { [[ "$ACTIVE_TMP" == "$WEEKLY/"* ]] ||
         [[ "$ACTIVE_TMP" == "$MONTHLY/"* ]]; } &&
       [ -d "$ACTIVE_TMP" ] && [ ! -L "$ACTIVE_TMP" ]; then
        rm -rf -- "$ACTIVE_TMP"
    fi
}
trap cleanup EXIT

# Reuse an existing daily generation only after checksum verification.
if [ -e "$FINAL" ]; then
    verify_backup_dir "$FINAL" ||
        fail "Existing daily backup failed verification: $FINAL"
    log "Existing daily backup verified; reusing: $FINAL"
else
    WORK="$STAGING/${DATE}-$$"
    mkdir -m 700 "$WORK" ||
        fail "Cannot create staging directory"

    log "Starting PostgreSQL logical backup for LXC $CTID"

    # Save global objects, including role password hashes.
    pct exec "$CTID" -- runuser -u postgres -- \
        pg_dumpall --globals-only > "$WORK/globals.sql" ||
        fail "Global objects dump failed"

    # Save database inventory.
    pct exec "$CTID" -- runuser -u postgres -- \
        psql -X -At -d postgres -c "
            SELECT datname
            FROM pg_database
            WHERE datallowconn AND NOT datistemplate
            ORDER BY datname;
        " > "$WORK/database-list.txt" ||
        fail "Database inventory query failed"

    [ -s "$WORK/database-list.txt" ] ||
        fail "Database inventory is empty"

    # Save PostgreSQL version.
    pct exec "$CTID" -- runuser -u postgres -- \
        psql -X -At -d postgres -c "SELECT version();" \
        > "$WORK/postgresql-version.txt" ||
        fail "PostgreSQL version query failed"

    # Save extension inventory and database dumps.
    while IFS= read -r db; do
        [ -n "$db" ] || continue

        case "$db" in
            *[!A-Za-z0-9_-]*)
                fail "Unexpected database name: $db"
                ;;
        esac

        {
            printf '%s\t' "$db"
            pct exec "$CTID" -- runuser -u postgres -- \
                psql -X -At -F $'\t' -d "$db" -c \
                "SELECT extname, extversion FROM pg_extension ORDER BY extname;" ||
                fail "Extension query failed for $db"
        } >> "$WORK/extensions.tsv" ||
            fail "Cannot write extension inventory"

        log "Dumping database: $db"
        pct exec "$CTID" -- runuser -u postgres -- \
            pg_dump -Fc -d "$db" > "$WORK/${db}.dump" ||
            fail "Database dump failed: $db"

        [ -s "$WORK/${db}.dump" ] ||
            fail "Database dump is empty: $db"

    done < "$WORK/database-list.txt"

    [ -s "$WORK/globals.sql" ] ||
        fail "Global objects dump is empty"

    # Create checksums for all backup files.
    (
        cd "$WORK" || exit 1
        find . -maxdepth 1 -type f ! -name SHA256SUMS -printf '%f\n' |
            LC_ALL=C sort |
            while IFS= read -r file; do
                sha256sum -- "$file"
            done
    ) > "$WORK/SHA256SUMS" ||
        fail "Checksum generation failed"

    verify_backup_dir "$WORK" ||
        fail "Staging checksum verification failed"

    # Publish daily backup atomically.
    [ ! -e "$FINAL" ] ||
        fail "Daily backup appeared during this run: $FINAL"

    mv -T -- "$WORK" "$FINAL" ||
        fail "Cannot publish daily backup"

    WORK=""
    log "Daily backup published: $FINAL"
fi

# Create a verified hard-link generation and publish it atomically.
create_generation() {
    local source="$1"
    local parent="$2"
    local name="$3"
    local target="$parent/$name"
    local tmp="$parent/.${name}.tmp.$$"

    case "$parent:$name" in
        "$WEEKLY":????-W??|"$MONTHLY":????-??)
            ;;
        *)
            fail "Invalid generation target: $target"
            ;;
    esac

    if [ -e "$target" ]; then
        verify_backup_dir "$target" ||
            fail "Existing generation failed verification: $target"
        log "Existing generation verified: $target"
        return 0
    fi

    [ ! -e "$tmp" ] ||
        fail "Temporary generation already exists: $tmp"

    ACTIVE_TMP="$tmp"

    cp -al -- "$source" "$tmp" ||
        fail "Cannot create temporary hard-link generation: $tmp"

    verify_backup_dir "$tmp" ||
        fail "Temporary generation failed verification: $tmp"

    [ ! -e "$target" ] ||
        fail "Generation target appeared during creation: $target"

    mv -T -- "$tmp" "$target" ||
        fail "Cannot publish generation: $target"

    ACTIVE_TMP=""
    log "Generation published: $target"
}

# Weekly generation: Sunday only.
if [ "$(date '+%u')" = "7" ]; then
    create_generation "$FINAL" "$WEEKLY" "$WEEK"
fi

# Monthly generation: first day of month only.
if [ "$DAY" = "01" ]; then
    create_generation "$FINAL" "$MONTHLY" "$MONTH"
fi

# Prune only validated generation directories.
prune_generations() {
    local dir="$1"
    local kind="$2"
    local keep="$3"
    local name
    local target
    local -a generations=()

    mapfile -t generations < <(
        find "$dir" -mindepth 1 -maxdepth 1 -type d \
            -printf '%f\n' | LC_ALL=C sort -r
    )

    for name in "${generations[@]}"; do
        case "$kind:$name" in
            daily:????-??-??|weekly:????-W??|monthly:????-??)
                ;;
            *)
                fail "Unexpected generation name in $dir: $name"
                ;;
        esac
    done

    if [ "${#generations[@]}" -gt "$keep" ]; then
        for name in "${generations[@]:$keep}"; do
            target="$dir/$name"

            [ -d "$target" ] && [ ! -L "$target" ] ||
                fail "Prune target is not a real directory: $target"

            rm -rf -- "$target" ||
                fail "Cannot prune generation: $target"

            log "Pruned generation: $target"
        done
    fi
}

prune_generations "$DAILY" daily 7
prune_generations "$WEEKLY" weekly 4
prune_generations "$MONTHLY" monthly 3

log "PostgreSQL logical backup completed successfully"
SCRIPT_EOF

  echo
  echo "===== 2. CHECK NEW SCRIPT SYNTAX ====="
  bash -n "$NEW"
  SYNTAX_EXIT=$?
  echo "BASH_SYNTAX_EXIT=$SYNTAX_EXIT"

  if [ "$SYNTAX_EXIT" -eq 0 ]; then
    echo
    echo "===== 3. INSTALL NEW SCRIPT ====="
    install -o root -g root -m 700 "$NEW" "$SCRIPT"
    INSTALL_EXIT=$?
    echo "INSTALL_EXIT=$INSTALL_EXIT"

    if [ "$INSTALL_EXIT" -eq 0 ]; then
      rm -f -- "$NEW"
      echo
      echo "===== 4. VERIFY INSTALLED SCRIPT ====="
      stat -c '%A %U:%G %n' "$SCRIPT"
      bash -n "$SCRIPT"
      echo "INSTALLED_SYNTAX_EXIT=$?"
    fi
  fi
else
  echo "ABORT: original script backup was not created"
fi

echo
echo "===== TIMER STATE (MUST REMAIN DISABLED) ====="
systemctl is-enabled pg-logical-backup.timer
systemctl is-active pg-logical-backup.timer
```

元のスクリプトの保存・置き換え・Bash の構文の検査は、すべて終了コード `0` でした。所有者と権限は `root:root`、`700` です。

## 4.3　置いた内容を確かめる

端末に貼り付けたときに文字が混ざっていないかを、ファイルの中身で確かめます。

> **実行先：pve**

```bash
SCRIPT="/usr/local/sbin/pg-logical-backup.sh"

echo "===== INSTALLED SCRIPT: FULL CONTENT ====="
nl -ba "$SCRIPT"

echo
echo "===== SCRIPT CHECKSUM ====="
sha256sum "$SCRIPT"

echo
echo "===== ORIGINAL SCRIPT BACKUP CHECKSUM ====="
sha256sum /root/pg-logical-backup.sh.before-safety-fix-20261122

echo
echo "===== IMPORTANT FUNCTION MARKERS ====="
grep -nE '^(verify_backup_dir|cleanup|create_generation|prune_generations)\(\)|Daily backup|Weekly generation|Monthly generation|completed successfully|rm -rf|cp -al|mv -T' "$SCRIPT"

echo
echo "===== TIMER STATE ====="
systemctl is-enabled pg-logical-backup.timer
systemctl is-active pg-logical-backup.timer
```

全279行を確かめ、意図した対策がすべて入っていることを確認しました。

| 対策 | 結果 |
|---|---|
| すでにある日次の SHA256 を確かめる | 入っている |
| 日次を再利用する | 入っている |
| 週次・月次を一時ディレクトリに作る | 入っている |
| 公開の前にチェックサムを確かめる | 入っている |
| `mv -T` で世代を公開する | 入っている |
| 異常で終わったときに一時データを消す | 入っている |
| 世代の名前を確かめる | 入っている |
| 世代の数 | 7日・4週・3か月 |

# 第5章　毎日 02:00 のタイマーを有効にする

この操作ではすぐにバックアップは動きません。次の実行は 2026年11月23日（月）02:00 です。LXC 109 の Proxmox のバックアップのジョブは、まだ無効のままにします。

> **実行先：pve**

```bash
echo "===== ENABLE POSTGRESQL BACKUP TIMER ====="
systemctl enable --now pg-logical-backup.timer
echo "ENABLE_EXIT=$?"

echo
echo "===== ENABLED STATE ====="
systemctl is-enabled pg-logical-backup.timer

echo
echo "===== ACTIVE STATE ====="
systemctl is-active pg-logical-backup.timer

echo
echo "===== TIMER STATUS ====="
systemctl status pg-logical-backup.timer --no-pager -l

echo
echo "===== NEXT SCHEDULE ====="
systemctl list-timers --all pg-logical-backup.timer --no-pager
```

| 項目 | 状態 |
|---|---|
| タイマー | `enabled`・`active (waiting)` |
| 実行の時刻 | 毎日 02:00（日本時間） |
| 次の実行 | 2026年11月23日 02:00 |
| 対象 | LXC 109 の PostgreSQL |
| 保存先 | TrueNAS の NFS `/mnt/pve/backup/postgresql` |
| 世代 | daily 7・weekly 4・monthly 3 |

次の日の実行の結果は第43部で確かめます。

# おわりに

第40部で、PostgreSQL の論理バックアップを完成させ、自動で動くようにしました。

| 項目 | 結果 |
|---|---|
| ハードリンクの試験 | 合格（同じ inode・リンク数2） |
| サービス・タイマー | `pg-logical-backup.service`・`.timer`（毎日 02:00）を登録 |
| 初めてのバックアップ | 17個の DB とグローバルオブジェクト。チェックサム21項目 `OK`、`pg_restore --list` 17個成功、権限 `600` |
| スクリプト | 再実行で直せる安全な版（279行）に置き換えた。元は `/root/pg-logical-backup.sh.before-safety-fix-20261122` |
| タイマー | 有効（`enabled`・`active`） |
| まだのこと | LXC 109 の Proxmox のバックアップ、復元の試験 |

次の第41部では、LXC 109 を Proxmox で TrueNAS にバックアップし、別の番号の LXC に復元して試験します。
