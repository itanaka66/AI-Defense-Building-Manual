---
title: "AI自律型サイバー防御システム 構築マニュアル 第3巻"
subtitle: "第64部　FSSの封印を動かして確かめる"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第64部です。第62部で FSS の鍵を作り、第63部で検証の鍵を Proxmox のホストに移しました。ここでは、journald に封印を始めさせ、検証の鍵で確かめます。

1. journald を再起動し、封印の状態を確かめる
2. 封印のタグ（`Tag objects`）が0のままだった理由を調べる
3. journal を切り替えて（`journalctl --rotate`）新しいファイルを作り、封印されることを確かめる
4. 検証の鍵で、封印した journal を暗号の上で確かめる

ログの削除・容量の整理・鍵の変更はしません。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

# 第1章　journald を再起動する

## 1.1　再起動と封印の状態

VM 230 の journald だけを1回再起動します。

> **実行先：VM 230**

```bash
echo "===== VM230: RESTART JOURNALD AND CHECK FSS SEALING ====="

echo
echo "--- 1. Restart systemd-journald ---"
systemctl restart systemd-journald.service
RESTART_STATUS=$?
echo "RESTART_EXIT_STATUS=$RESTART_STATUS"

if [ "$RESTART_STATUS" -ne 0 ]; then
    echo "JOURNALD_RESTART=FAIL"
    exit "$RESTART_STATUS"
fi

echo
echo "--- 2. Service runtime status ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID -p Result -p NRestarts \
  -p ExecMainStartTimestamp

echo
echo "--- 3. Journal files and FSS tag counts ---"
find /var/log/journal -type f -name '*.journal' -print0 |
while IFS= read -r -d '' f; do
    echo
    echo "FILE=$(basename "$f")"
    journalctl --header --file="$f" 2>/dev/null |
      grep -E '^(File path|State|Compatible flags|Incompatible flags|Tag objects):' ||
      true
done

echo
echo "--- 4. Recent journald messages ---"
journalctl -u systemd-journald.service -n 12 --no-pager

echo
echo "JOURNALD_RESTARTED=YES"
echo "FSS_TAG_VERIFICATION=NOT_YET_CONFIRMED"
echo "AI_DEFENSE_MANAGER_RESTARTED=NO"
echo "RSYSLOG_RESTARTED=NO"
echo "CONFIGURATION_MODIFIED=NO"
```

再起動は成功しましたが、すべての journal のファイルで `Tag objects` は `0` でした。

## 1.2　時間をおいて確かめる

> **実行先：VM 230**

```bash
echo "===== VM230: FSS POST-RESTART SEALING AUDIT ====="

echo
echo "--- 1. Current time ---"
date --iso-8601=seconds

echo
echo "--- 2. FSS sealing key metadata ---"
stat -c 'owner=%U:%G mode=%a size=%s modified=%y' \
  /var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169/fss

echo
echo "--- 3. Current journal header ---"
journalctl --header --file=/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169/system.journal |
  grep -E '^(State|Compatible flags|Incompatible flags|Tag objects):'

echo
echo "--- 4. Journal entry timestamps ---"
journalctl -n 5 --no-pager -o short-iso

echo
echo "--- 5. journald runtime health ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID -p Result -p NRestarts

echo
echo "FSS_KEY_CONTENT_DISPLAYED=NO"
echo "CONFIGURATION_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

再起動から約43分たっても、`Tag objects` は `0` のままでした。journald は `active (running)`・`NRestarts=0` で、FSS の鍵のファイルもあり（`root:systemd-journal`・`600`）、FSS に関係するエラーもありませんでした。systemd は `+GCRYPT` 付きで作られ、journald に `libgcrypt` も読み込まれていました。

> **参考：** 鍵を作るときの `--interval=15min` は、封印の鍵を変える間隔で、タグを書く間隔ではありません。また、`journalctl --verify --verify-key=…` は、FSS を使っていない journal でもふつうの整合性の検査が通れば `PASS` を返すことがあるので、`PASS` だけでは FSS が動いている証拠になりません。

# 第2章　タグが0だった理由

> **実行先：VM 230**

```bash
echo "===== VM230: FSS KEY AND JOURNAL CREATION TIMELINE ====="

JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"
FSS="$JDIR/fss"
JOURNAL="$JDIR/system.journal"

echo
echo "--- 1. FSS key metadata (contents hidden) ---"
stat -c 'PATH=%n%nOWNER=%U:%G MODE=%a SIZE=%s%nBIRTH=%w%nMTIME=%y' "$FSS"

echo
echo "--- 2. Current journal metadata ---"
stat -c 'PATH=%n%nOWNER=%U:%G MODE=%a SIZE=%s%nBIRTH=%w%nMTIME=%y' "$JOURNAL"

echo
echo "--- 3. Journald startup time ---"
systemctl show systemd-journald.service \
  -p ActiveState -p MainPID -p ExecMainStartTimestamp

echo
echo "--- 4. FSS-related journald messages ---"
journalctl -u systemd-journald.service \
  --since "2026-11-24 00:00:00" --no-pager -o short-iso |
  grep -iE 'seal|fss|journal|key|error|fail|warning' |
  tail -n 80

echo
echo "--- 5. Effective Seal configuration ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -n -i -B3 -A3 'Seal'

echo
echo "FSS_KEY_CONTENT_DISPLAYED=NO"
echo "CONFIGURATION_MODIFIED=NO"
echo "JOURNAL_FILES_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

| 項目 | 時刻（UTC） |
|---|---|
| いまの `system.journal` を作った | 11月23日 20:40:55 |
| FSS の鍵のファイルを作った | 11月24日 00:03:37 |
| journald を再起動した | 11月24日 00:50:23 |
| いまの journal の最後の更新 | 11月24日 01:40:03 |

いまの `system.journal` は、**FSS の鍵を作るより約3時間23分前からあったファイル**で、journald を再起動しても、そのファイルを使い続けていました。FSS に対応する印（`SEALED`）は、新しいファイルのヘッダーを作るときに付けられ、すでにあるファイルに後から付くことはありません。そこで、journal を切り替えて新しいファイルを作ります。

# 第3章　journal を切り替える

いまの journal のファイルを保管に回し（アーカイブ）、新しいファイルに切り替えます。ログは消えません。

> **実行先：VM 230**

```bash
echo "===== VM230: APPROVED JOURNAL ROTATION AND FSS VERIFICATION ====="

JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"

echo
echo "--- 1. Execute approved journal rotation ---"
journalctl --rotate
ROTATE_STATUS=$?
echo "ROTATE_EXIT_STATUS=$ROTATE_STATUS"

if [ "$ROTATE_STATUS" -ne 0 ]; then
    echo "ROTATION_FAILED=YES"
    exit "$ROTATE_STATUS"
fi

echo
echo "--- 2. Current system journal header ---"
journalctl --header --file="$JDIR/system.journal"

echo
echo "--- 3. Current user journal headers ---"
for f in "$JDIR"/user-*.journal; do
    [ -f "$f" ] || continue
    echo
    echo "FILE=$f"
    journalctl --header --file="$f" |
      grep -E '^(State|Compatible flags|Incompatible flags|Objects|Tag objects|Entry objects):'
done

echo
echo "--- 4. Journal files created or archived ---"
find "$JDIR" -maxdepth 1 -type f \
  \( -name 'system*.journal' -o -name 'user-*.journal' \) \
  -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %f\n' |
  sort

echo
echo "FSS_KEY_CONTENT_DISPLAYED=NO"
echo "VACUUM_OR_DELETION=NO"
echo "SERVICE_RESTARTED=NO"
```

切り替えたあとの `system.journal` は次のとおりでした。

| 項目 | 結果 |
|---|---|
| `Compatible flags` | `SEALED SEALED_CONTINUOUS TAIL_ENTRY_BOOT_ID` |
| `Tag objects` | 7 |
| `State` | `ONLINE` |

**FSS が有効になり、実際にタグが作られています。** `user-1000` の journal は、このときは FSS に対応していませんでした。

# 第4章　検証の鍵で確かめる

封印されたいまの `system.journal` を、検証の鍵で確かめます（鍵の中身は表示しません）。

> **実行先：VM 230**

```bash
echo "===== VM230: FSS VERIFICATION OF SEALED CURRENT JOURNAL ====="

JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"
KEY="/root/fss-verification-key-20261124.txt"
JOURNAL="$JDIR/system.journal"

echo
echo "--- 1. Confirm current journal is FSS sealed ---"
journalctl --header --file="$JOURNAL" |
  grep -E '^(State|Compatible flags|Tag objects):'

echo
echo "--- 2. Verify current journal using FSS verification key ---"
journalctl --verify \
  --verify-key="$(cat "$KEY")" \
  --file="$JOURNAL"
VERIFY_STATUS=$?
echo "FSS_VERIFY_EXIT_STATUS=$VERIFY_STATUS"

echo
echo "FSS_KEY_CONTENT_DISPLAYED=NO"
echo "JOURNAL_FILES_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

| 確かめたこと | 結果 |
|---|---|
| journal の状態 | `ONLINE` |
| `SEALED`・`SEALED_CONTINUOUS` | ある |
| `Tag objects` | 7 |
| `journalctl --verify --verify-key` | `PASS`（終了コード `0`） |

出力は次のとおりでした。

```text
PASS: /var/log/journal/.../system.journal
=> Validated from Tue 2026-11-24 01:43:04 UTC
   to Tue 2026-11-24 01:30:00 UTC,
   final 13min 4.084593s entries not sealed.
```

「final 13min … entries not sealed」は失敗ではありません。最後に封印した時刻のあとに足されたおよそ13分のログが、まだ封印の対象になっていないという意味で、次の封印で含まれます。

# おわりに

第64部で、VM 230 の journal の FSS の封印を動かし、暗号の上で確かめました。

| 項目 | 結果 |
|---|---|
| タグが0だった理由 | FSS の鍵より前に作った journal のファイルを使い続けていた |
| 対策 | `journalctl --rotate` で新しいファイルを作った |
| 封印 | `SEALED SEALED_CONTINUOUS`、`Tag objects` 7 |
| 検証 | `journalctl --verify --verify-key` が `PASS` |

ただし、この検証は VM 230 の中で行ったものです。VM 230 が乗っ取られた場合に備えて、次の第65部では、**VM 230 とは別のホストで**確かめます。
