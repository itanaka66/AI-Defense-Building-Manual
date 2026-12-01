---
title: "AI自律型サイバー防御システム 構築マニュアル 第2巻"
subtitle: "第31部　ログの切り替えでCollectorが読めなくなる原因と対策"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第31部です。第2巻の第30部の最後で、Collector の読み取りの処理を確かめたあと、Wazuh のアラートのログがどう切り替わるか（ローテーション）を調べ始めました。ここではその続きとして、次のことを行います。

1. Wazuh のアラートのログが、いつ・どのように切り替わるかを読み取りだけで調べる
2. 11月21日の切り替えのあと、Collector が新しいファイルを開けず `PermissionError` を出し続けていた原因を突き止める
3. 日付ごとのディレクトリ（`2026`、`2026/Nov`）に **Default ACL**（新しく作られるファイル・ディレクトリに引き継がれる ACL）を足す
4. 一時ファイルで、ACL が引き継がれることを試し、実際の切り替えの前の状態を記録する

わかった原因は次のとおりです。

- アラートのファイルは `alerts/2026/Nov/ossec-alerts-21.json` のように日付ごとに作られ、`alerts.json` はそのファイルへのハードリンク（同じ inode）になっている
- `/var/ossec/logs/alerts` には Default ACL があるが、その下の `2026` と `2026/Nov` には Default ACL がなかった
- そのため、日付が変わって新しいファイルが作られると、Collector のユーザー（`wazuh-collector`）に読み取りの権限が付かなかった

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 220**：security-core（root）
  - **postgresql**：LXC 109（192.168.0.151）。OS のユーザー `postgres`
- 時刻は、とくに断りがなければ UTC です（日本時間はその9時間後）。

# 第1章　ログの切り替えの方式を調べる

## 1.1　logrotate の設定

> **実行先：VM 220**

OS の logrotate に、Wazuh のアラートのログの設定があるかを探します。

```bash
grep -R -n -E 'alerts\.json|/var/ossec/logs/alerts|copytruncate|rotate|compress' /etc/logrotate.conf /etc/logrotate.d /var/ossec/etc 2>/dev/null | head -160
```

`/etc/logrotate.d` に `alerts.json` を対象にした設定はなく、`copytruncate`（ファイルを切り詰める方式）の設定もありませんでした。アラートのログは、OS の logrotate ではなく Wazuh 自身が切り替えています。

## 1.2　アラートのファイルの一覧

```bash
find /var/ossec/logs/alerts -maxdepth 2 -type f -printf '%i %s %TY-%Tm-%Td %TH:%TM:%TS %p\n' | sort -k3,4
```

`alerts` の直下には `alerts.log`（inode 5409380）と `alerts.json`（inode 5409517）だけがありました。サブディレクトリまで含めて見ます。

```bash
find /var/ossec/logs/alerts -type f -printf '%i %s %TY-%Tm-%Td %TH:%TM:%TS %p\n' | sort -k3,4
```

次のことがわかりました。

- 17日〜20日のログは `2026/Nov/ossec-alerts-17.json.gz` のように圧縮されている（`.sum` も付く）
- `alerts.json` と `2026/Nov/ossec-alerts-21.json` は同じ inode（5409517）で、ハードリンクになっている

切り替わった古いログは、ふつうの `.json` としては残りません。

## 1.3　古い inode が見つからないときの Collector の動き

```bash
sed -n '350,460p' /usr/local/lib/wazuh-collector/collector.py
```

`open_initial_file()` は、保存してある inode が今のファイルと違うとき、圧縮されていない `.json` から古い inode を探し、見つかればその位置から読み直します。見つからなければ例外を出して止まり、**今のファイルの最後へ黙って飛ばすことはしません**。データを飛ばさない安全側の作りです。

## 1.4　Wazuh の切り替えの設定

```bash
sed -n '270,300p' /var/ossec/etc/internal_options.conf
```

| 設定 | 値 | 意味 |
|---|---|---|
| `monitord.day_wait` | 10 | 切り替え・圧縮・署名の前に10秒待つ |
| `monitord.compress` | 1 | 圧縮する |
| `monitord.sign` | 1 | 署名する |
| `monitord.rotate_log` | 1 | ふつうのログと JSON のログを毎日切り替える |

ログに残っている切り替えの記録を見ます。

```bash
grep -Ei 'rotat|compress|alerts\.json|alerts.*json' /var/ossec/logs/ossec.log | tail -80
```

```text
2026/11/21 00:00:10 wazuh-monitord: INFO: Starting new log after rotation.
```

11月21日の 00:00:10 に切り替わっていました。

# 第2章　切り替えのあとに読めなくなった原因

## 2.1　切り替えの前後の Collector のログ

```bash
journalctl -u wazuh-collector.service --since "2026-11-20 23:55:00" --until "2026-11-21 00:15:00" --no-pager -o short-iso
```

00:14:24 から 00:14:59 まで、毎秒次のエラーが出ていました。

```text
ERROR Failed to open current alert file: PermissionError
```

切り替えで新しく作られたファイルを、Collector が開けなかったということです。

## 2.2　ACL を確かめる

```bash
getfacl -p /var/ossec/logs/alerts /var/ossec/logs/alerts/alerts.json /var/ossec/logs/alerts/2026/Nov/ossec-alerts-21.json
```

`/var/ossec/logs/alerts` には Default ACL（`default:user:wazuh-collector:r-x` など）があり、今のファイル（`alerts.json` と `ossec-alerts-21.json`）には `user:wazuh-collector:r--` が付いていました（第29部で付けたものです）。ただし、日付ごとのファイルが作られるのは `2026/Nov` の中です。

```bash
getfacl -p /var/ossec/logs/alerts/2026 /var/ossec/logs/alerts/2026/Nov
```

`2026` と `2026/Nov` には、ふつうの ACL（`user:wazuh-collector:r-x`）はありましたが、**Default ACL がありませんでした**。このため、`2026/Nov` の中に新しく作られるファイルには、Collector の読み取りの権限が引き継がれません。

## 2.3　ファイルを作っているプロセス

```bash
ps -eo pid,ppid,user,group,comm,args | grep -E '[w]azuh-monitord|[w]azuh-analysisd'
```

`wazuh-analysisd`（PID 1701）と `wazuh-monitord`（PID 1873）は、どちらも `wazuh` のユーザーで動いていました。どちらがファイルを開いているかを見ます。

```bash
for p in 1701 1873; do echo "===== PID $p ====="; ls -l /proc/$p/fd 2>/dev/null | grep -E 'alerts(\.json|/)|ossec-alerts'; done
```

`wazuh-analysisd` が `ossec-alerts-21.json` と `ossec-alerts-21.log` を書き込み用に開いていました。JSON のアラートのファイルを作っているのは `wazuh-analysisd` です。そのプロセスの umask を見ます。

```bash
grep -E '^(Umask|Uid|Gid):' /proc/1701/status
```

```text
Umask:  0027
Uid:    110     110     110     110
Gid:    110     110     110     110
```

```bash
stat -c '%n | mode=%a (%A) | owner=%U:%G | inode=%i' /var/ossec/logs/alerts/2026/Nov/ossec-alerts-21.json /var/ossec/logs/alerts/alerts.json
```

ファイルは `0640`（`-rw-r-----`）、所有者は `wazuh:wazuh` でした。umask だけでは `wazuh-collector` に読み取りの権限は付きません。

# 第3章　Default ACL を足す

`2026` と `2026/Nov` に、次の Default ACL を足します。ふつうの ACL は変えず、新しく作られるものへの引き継ぎだけを足します。Wazuh の再起動も要りません。

| 対象 | 引き継ぐ権限 |
|---|---|
| 所有者 | `rwx` |
| `wazuh-collector` | `r-x`（読み取りと通過だけ。書き込みはなし） |
| グループ | `r-x` |
| その他 | なし |

ファイルは `0640` で作られるため、マスクによって `wazuh-collector` の実際の権限は `r--` になります。

> **実行先：VM 220**

```bash
setfacl -m d:u::rwx,d:u:wazuh-collector:r-x,d:g::r-x,d:m::r-x,d:o::--- /var/ossec/logs/alerts/2026 /var/ossec/logs/alerts/2026/Nov
```

何も表示されずに終わります。確かめます。

```bash
getfacl -p /var/ossec/logs/alerts/2026 /var/ossec/logs/alerts/2026/Nov
```

2つのディレクトリとも、ふつうの ACL はそのままで、次の Default ACL が付きました。

```text
default:user::rwx
default:user:wazuh-collector:r-x
default:group::r-x
default:mask::r-x
default:other::---
```

Collector が動いていて、今のファイルを読めることを確かめます。

```bash
systemctl is-active wazuh-collector.service; runuser -u wazuh-collector -- test -r /var/ossec/logs/alerts/alerts.json; echo "ALERT_READABLE=$?"
```

`active` と `ALERT_READABLE=0` が表示されました。

# 第4章　切り替えの前の状態を記録する

## 4.1　時刻とファイル

```bash
echo '===== SYSTEM TIME ====='; date --iso-8601=seconds; timedatectl show -p Timezone -p NTPSynchronized; echo '===== ALERT FILES ====='; stat -c '%n | inode=%i | size=%s | mtime=%y | mode=%a' /var/ossec/logs/alerts/alerts.json /var/ossec/logs/alerts/2026/Nov/ossec-alerts-21.json; echo '===== ROTATION SETTINGS ====='; grep -E '^monitord\.(day_wait|compress|rotate_log|size_rotate|daily_rotations|keep_log_days)=' /var/ossec/etc/internal_options.conf
```

時刻は UTC で NTP と同期しており、`alerts.json` と日付のファイルは同じ inode（5409517）、883,525 バイトでした。

## 4.2　Collector の読み取り位置

状態ファイルのうち、inode と位置（offset）だけを表示し、今のファイルと比べます。

```bash
python3 - <<'PY'
import json, os
state_path = "/var/lib/wazuh-collector/state.json"
alert_path = "/var/ossec/logs/alerts/alerts.json"
with open(state_path) as f:
    state = json.load(f)
st = os.stat(alert_path)
print("STATE_INODE:", state.get("inode"))
print("STATE_OFFSET:", state.get("offset"))
print("CURRENT_INODE:", st.st_ino)
print("CURRENT_SIZE:", st.st_size)
print("INODE_MATCH:", state.get("inode") == st.st_ino)
print("OFFSET_AT_EOF:", state.get("offset") == st.st_size)
print("UNPROCESSED_BYTES:", max(0, st.st_size - state.get("offset", 0)) if state.get("inode") == st.st_ino else "inode mismatch")
PY
```

```text
STATE_INODE: 5409517
STATE_OFFSET: 883525
CURRENT_INODE: 5409517
CURRENT_SIZE: 883525
INODE_MATCH: True
OFFSET_AT_EOF: True
UNPROCESSED_BYTES: 0
```

Collector はファイルの最後まで読み終えていました。

## 4.3　サービスと保存の状態

```bash
journalctl -u wazuh-collector.service --since "2026-11-21 12:45:00 UTC" --no-pager | grep -Ei 'starting|connected|insert|duplicate|error|exception|rotation|warning' | tail -60
```

該当するログはありませんでした（新しいアラートを保存するだけではログを出さない作りのため、異常ではありません）。

```bash
systemctl show wazuh-collector.service -p ActiveState -p SubState -p MainPID -p NRestarts -p ExecMainStatus
```

`ActiveState=active`、`SubState=running`、`NRestarts=0`、`ExecMainStatus=0` でした。

> **実行先：postgresql**（OS のユーザー `postgres`。すでに `postgres` で入っているので `sudo` は使いません）

```bash
psql -d security_workbench -c "SELECT COUNT(*) AS events_last_15m, COUNT(DISTINCT event_id) AS distinct_event_ids, MAX(ingested_at) AS latest_ingested_at FROM incident.alert_events WHERE ingested_at >= NOW() - INTERVAL '15 minutes';"
```

直近15分に4件（異なる `event_id` も4件）が保存されていました。

# 第5章　ACL が引き継がれることを試す

## 5.1　新しいファイル

本物のログのファイルと同じ `0640` の一時ファイルを `wazuh` のユーザーで作り、Collector のユーザーで読めるかを試します。試したら消します。

> **注意**：このあとのコマンドは、`exit` や `set -e` を使わない形にしています。シェルを終わらせるコマンドを使うと、コンソールが閉じてしまうことがあります。また、`mktemp` は `0600` でファイルを作るため、そのままではマスクが `---` になって読めません。必ず `chmod 640` をしてから試します。

> **実行先：VM 220**

```bash
f=$(runuser -u wazuh -- mktemp /var/ossec/logs/alerts/2026/Nov/.acl-inherit-test.XXXXXX)
echo "TEST_FILE=$f"
chmod 640 "$f"
echo "===== ACL ====="
getfacl -p "$f"
echo "===== READ TEST ====="
runuser -u wazuh-collector -- test -r "$f"
echo "COLLECTOR_READ_TEST_EXIT=$?"
rm -f "$f"
echo "TEST_FILE_REMOVED"
```

```text
user:wazuh-collector:r-x        #effective:r--
group::r-x                      #effective:r--
mask::r--
other::---

===== READ TEST =====
COLLECTOR_READ_TEST_EXIT=0
TEST_FILE_REMOVED
```

ACL が引き継がれ、実際の権限は `r--` で、Collector のユーザーで読めました。

## 5.2　新しい月のディレクトリ

12月になると `2026/Dec` が作られます。`2026` の中に一時ディレクトリを作り、その中のファイルまで引き継がれるかを試します。

```bash
d=$(runuser -u wazuh -- mktemp -d /var/ossec/logs/alerts/2026/.acl-month-test.XXXXXX)
echo "TEST_DIR=$d"
chmod 750 "$d"
echo "===== NEW DIRECTORY ACL ====="
getfacl -p "$d"
runuser -u wazuh -- sh -c 'umask 0027; : > "$1/test.json"' sh "$d"
echo "===== NEW FILE ACL ====="
getfacl -p "$d/test.json"
runuser -u wazuh-collector -- test -r "$d/test.json"
echo "COLLECTOR_READ_TEST_EXIT=$?"
rm -f "$d/test.json"
rmdir "$d"
echo "TEST_DIRECTORY_REMOVED"
```

`COLLECTOR_READ_TEST_EXIT=0` と `TEST_DIRECTORY_REMOVED` が表示されました。新しい月のディレクトリの中のファイルも、Collector のユーザーで読めます。

# 第6章　切り替えを待つ前の確認

## 6.1　Wazuh の記録とプロセス

```bash
grep -E 'wazuh-monitord:|wazuh-analysisd:' /var/ossec/logs/ossec.log | grep -Ei 'rotation|rotate|compress|archive|new log|error|warn' | tail -40
```

切り替えの記録は 11月21日 00:00:10 の1件だけでした。

```bash
for p in 1701 1873; do
  echo "===== PID $p ====="
  ps -p "$p" -o pid,user,group,comm
  ls -l "/proc/$p/fd" 2>/dev/null | grep -E 'alerts.*json|ossec-alerts.*json'
done
```

JSON のファイルを開いているのは、引き続き `wazuh-analysisd`（PID 1701）だけでした。今のファイルの ACL を、切り替えのあとと比べるために記録します。

```bash
getfacl -p /var/ossec/logs/alerts/2026/Nov/ossec-alerts-21.json
```

```text
user::rw-
user:wazuh-collector:r--
group::r--
mask::r--
other::---
```

## 6.2　Wazuh のバージョンと設定

```bash
echo "===== WAZUH VERSION ====="
 /var/ossec/bin/wazuh-analysisd -V 2>&1 | head -20
echo "===== PROCESS DETAILS ====="
ps -p 1701 -o pid,ppid,user,group,lstart,args
echo "===== EXECUTABLE ====="
readlink -f /proc/1701/exe
```

Wazuh は v4.14.10 で、`wazuh-analysisd` は 2026年11月21日 09:17:10 に起動していました。

```bash
grep -n -A8 -B4 -E 'jsonout_output|alerts_log|log_alert_level' /var/ossec/etc/ossec.conf
```

| 設定 | 値 |
|---|---|
| `jsonout_output` | `yes`（JSON のアラートを出す） |
| `alerts_log` | `yes` |
| `logall`・`logall_json` | `no`（すべてのイベントを保存することはしない） |
| `log_alert_level` | 3（レベル3以上を記録） |

```bash
getfacl -p /var/ossec/logs/alerts
```

`alerts` にも Default ACL があります。これで `alerts` → `2026` → `Nov` のすべてに Default ACL がそろい、将来の年・月のディレクトリにも引き継がれます。

## 6.3　切り替えの直前の基準

```bash
python3 - <<'PY'
import json, os
p = "/var/ossec/logs/alerts/alerts.json"
s = "/var/lib/wazuh-collector/state.json"
st = os.stat(p)
with open(s) as f:
    state = json.load(f)
print("CURRENT_INODE:", st.st_ino)
print("CURRENT_SIZE:", st.st_size)
print("STATE_INODE:", state.get("inode"))
print("STATE_OFFSET:", state.get("offset"))
print("INODE_MATCH:", state.get("inode") == st.st_ino)
print("OFFSET_AT_EOF:", state.get("offset") == st.st_size)
print("UNPROCESSED_BYTES:", st.st_size - state.get("offset", 0) if state.get("inode") == st.st_ino else "inode mismatch")
PY
```

inode 5409517、サイズと位置はどちらも 9,471,550 バイトで、読み残しは 0 でした。

```bash
find /var/ossec/logs/alerts/2026/Nov -maxdepth 1 -type f -printf '%TY-%Tm-%Td %TH:%TM:%TS | inode=%i | size=%s | %f\n' | sort
```

`ossec-alerts-22.json` はまだ作られていませんでした。これまでの切り替えはいずれも 00:00:10 前後のため、次は 11月22日 00:00:10（日本時間 09:00:10）ごろと見込みます。切り替えのあと（日本時間 09:05 以降）に、次のコマンドで確かめます。

```bash
echo "===== DAILY JSON FILES ====="
find /var/ossec/logs/alerts/2026/Nov -maxdepth 1 -type f -name 'ossec-alerts-*.json*' -printf '%TY-%Tm-%Td %TH:%TM:%TS | inode=%i | size=%s | %f\n' | sort
echo "===== CURRENT ALERT FILE ====="
stat -c '%n | inode=%i | size=%s | mode=%a' /var/ossec/logs/alerts/alerts.json
```

手で切り替えを起こしたり、Wazuh を再起動したりはせず、ふだんの切り替えを待ちます。

# おわりに

第31部で、ログの切り替えのあとに Collector が新しいファイルを読めなくなる原因を突き止め、対策しました。

| 項目 | 結果 |
|---|---|
| 切り替えの方式 | Wazuh（`wazuh-monitord`）が毎日 00:00:10 ごろに切り替え、古いログは `.json.gz` に圧縮 |
| `alerts.json` | 日付ごとのファイル（`2026/Nov/ossec-alerts-DD.json`）へのハードリンク |
| 止まった原因 | `2026`・`2026/Nov` に Default ACL がなく、新しいファイルに Collector の読み取りの権限が付かなかった |
| 対策 | `2026`・`2026/Nov` に Default ACL を足した（Collector は `r-x`、書き込みなし） |
| 試験 | 新しいファイル・新しい月のディレクトリとも、Collector のユーザーで読めた |
| 切り替えの前 | 読み残し 0、`NRestarts=0`、PostgreSQL への保存も続いている |

次の第32部では、実際の切り替えのあとに Collector が新しいファイルを読めたことを確かめ、過去に保存されなかったイベントを復旧します。
