---
title: "AI自律型サイバー防御システム 構築マニュアル 第2巻"
subtitle: "第42部　バックアップの保護とTrueNASのスナップショット"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第42部です。第41部までで、PostgreSQL の論理バックアップ（毎日 02:00）と LXC 109 の Proxmox のバックアップ（毎日 03:00）が TrueNAS の NFS に保存されるようになり、復元の試験にも合格しました。ここでは、保存したバックアップそのものを守ります。

1. バックアップのファイルを、root 以外のユーザーが読めないかを点検し、LXC のバックアップのディレクトリを root だけにする
2. 定期のバックアップのタイマーとジョブの状態を確かめる
3. TrueNAS のコンソールを使わず、**Proxmox から TrueNAS の API** でデータセットとスナップショットを調べる
4. TrueNAS の `backup` データセットに、日次・週次・月次の ZFS のスナップショットのタスクを作る

PostgreSQL の `globals.sql` にはロールのパスワードのハッシュが入ることがあり、LXC のアーカイブにはコンテナの中の設定や認証の情報が入ることがあります。そのため、読める人を root に限ります。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **pve**：Proxmox のホスト（root）
- TrueNAS の API のコマンドは `--user root` で、実行のたびに TrueNAS の root のパスワードを聞かれます。パスワードは端末に入力し、画面には表示されません。コマンドの中やチャット・メモには書かないでください。

# 第1章　バックアップの読み取りの権限を点検する

## 1.1　いまの権限

> **実行先：pve**

```bash
echo "===== BACKUP MOUNT ====="
findmnt -T /mnt/pve/backup

echo
echo "===== BACKUP DIRECTORY PERMISSIONS ====="
namei -l /mnt/pve/backup/postgresql/daily/2026-11-22/globals.sql
namei -l /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.tar.zst

echo
echo "===== POSTGRESQL BACKUP DIRECTORIES ====="
find /mnt/pve/backup/postgresql -maxdepth 3 -type d \
  -printf '%M %u:%g %p\n' | sort

echo
echo "===== POSTGRESQL BACKUP FILE PERMISSIONS ====="
find /mnt/pve/backup/postgresql -maxdepth 3 -type f \
  -printf '%M %u:%g %s bytes %p\n' | sort

echo
echo "===== LXC 109 BACKUP FILE PERMISSIONS ====="
stat -c '%A %a %U:%G %s bytes %n' \
  /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.tar.zst \
  /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.log

echo
echo "===== POSTGRESQL BACKUP ACL ====="
if command -v getfacl >/dev/null 2>&1; then
  getfacl -p /mnt/pve/backup/postgresql \
    /mnt/pve/backup/postgresql/daily \
    /mnt/pve/backup/postgresql/daily/2026-11-22 \
    /mnt/pve/backup/postgresql/daily/2026-11-22/globals.sql
else
  echo "getfacl is not installed; POSIX mode was checked above."
fi
```

PostgreSQL のバックアップは、ディレクトリがすべて `0700`、ファイル（`.dump`・`globals.sql`・`SHA256SUMS` など）がすべて `0600`、所有者は `root:root` でした。こちらは変える必要はありません。

一方、LXC 109 のアーカイブは `0644` でした。

## 1.2　LXC のバックアップのディレクトリ

> **実行先：pve**

```bash
echo "===== DUMP DIRECTORY PERMISSIONS ====="
namei -l /mnt/pve/backup/dump
stat -c '%A %a %U:%G %n' /mnt/pve/backup/dump

echo
echo "===== LXC 109 BACKUP FILE AND LOG ====="
stat -c '%A %a %U:%G %s bytes %n' \
  /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.tar.zst \
  /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.log

echo
echo "===== PROXMOX BACKUP JOB ====="
pvesh get /cluster/backup/lxc109-daily --output-format yaml

echo
echo "===== VZDUMP CONFIGURATION ====="
if test -f /etc/vzdump.conf; then
  sed -n '1,160p' /etc/vzdump.conf
else
  echo "/etc/vzdump.conf does not exist"
fi
```

| 対象 | 権限 | 評価 |
|---|---|---|
| `/mnt/pve/backup/dump/` | `0755` | 直す |
| LXC 109 のアーカイブ | `0644` | 直す |
| LXC 109 のログ | `0644` | 直す |
| PostgreSQL のバックアップ | `0700`・`0600` | よい |

`dump/` が `0755` で、アーカイブが `0644` なので、同じホストの一般のユーザーでもバックアップを読めます。

## 1.3　`dump/` を root だけにする

`dump/` ディレクトリだけを `0700` にします。所有者 `root:root`、TrueNAS の側の所有権・ACL、`/etc/vzdump.conf`、バックアップのジョブは変えません。root で動く Proxmox のバックアップ・復元・世代の管理はそのまま使えます。

> **実行先：pve**

```bash
chmod 700 /mnt/pve/backup/dump
```

## 1.4　変えたあとを確かめる

> **実行先：pve**

```bash
echo "===== DUMP DIRECTORY AFTER CHANGE ====="
stat -c '%A %a %U:%G %n' /mnt/pve/backup/dump
namei -l /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.tar.zst

echo
echo "===== DUMP DIRECTORY ACL ====="
getfacl -p /mnt/pve/backup/dump

echo
echo "===== POSTGRESQL BACKUP PERMISSIONS (UNCHANGED CHECK) ====="
stat -c '%A %a %U:%G %n' \
  /mnt/pve/backup/postgresql \
  /mnt/pve/backup/postgresql/daily \
  /mnt/pve/backup/postgresql/daily/2026-11-22 \
  /mnt/pve/backup/postgresql/daily/2026-11-22/globals.sql

echo
echo "===== NFS MOUNT STILL ACTIVE ====="
findmnt -T /mnt/pve/backup
```

`dump/` は `0700 root:root` になり、NFS の上にも反映されていました。アーカイブのファイル自体は `0644` のままですが、親のディレクトリが `0700` なので、root 以外はふつうのパスでは届きません。PostgreSQL のバックアップは `0700`・`0600` のままです。

> **注意：** この `0700` は、のちに LXC のバックアップの失敗の原因の一つになります（第43部）。対策は `dump/` を元に戻すことではなく、ジョブの一時ディレクトリをローカルにすることです。

## 1.5　定期のバックアップの状態

> **実行先：pve**

```bash
echo "===== POSTGRESQL BACKUP TIMER ====="
systemctl status pg-logical-backup.timer --no-pager -l

echo
echo "===== POSTGRESQL BACKUP SERVICE ====="
systemctl status pg-logical-backup.service --no-pager -l

echo
echo "===== POSTGRESQL BACKUP TIMER SCHEDULE ====="
systemctl list-timers --all pg-logical-backup.timer --no-pager

echo
echo "===== POSTGRESQL BACKUP RECENT LOG ====="
journalctl -u pg-logical-backup.service -n 40 --no-pager

echo
echo "===== PROXMOX LXC BACKUP JOB ====="
pvesh get /cluster/backup/lxc109-daily --output-format yaml

echo
echo "===== PROXMOX BACKUP TASKS ====="
pvenode task list --vmid 109 --limit 10
```

| 項目 | 結果 |
|---|---|
| `pg-logical-backup.timer` | `enabled`・`active`、次は11月23日 02:00 |
| `pg-logical-backup.service` | 前回は正常に終わった（`inactive (dead)` は oneshot のサービスとして正常） |
| `lxc109-daily` | `enabled=1`、次は11月23日 03:00 |
| 世代 | 日次7・週次4・月次3 |

# 第2章　Proxmox から TrueNAS の API を使う

TrueNAS（VM 100、`192.168.0.254`）の中の ZFS の情報は、Proxmox の `zfs list` では見えません。TrueNAS のコンソールで操作する代わりに、Proxmox から操作します。TrueNAS の SSH は待ち受けていない（`Connection refused`）ので、SSH は有効にせず、HTTPS の管理 API を使います。

## 2.1　API に届くか

認証の情報は送らず、応答だけを確かめます。

> **実行先：pve**

```bash
echo "===== TRUENAS HTTPS API V2 ====="
curl -k -sS --connect-timeout 5 --max-time 10 \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/system/version

echo
echo "===== TRUENAS HTTPS API V1 ====="
curl -k -sS --connect-timeout 5 --max-time 10 \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v1.0/system/version

echo
echo "===== TRUENAS HTTPS ROOT ====="
curl -k -sS -o /dev/null \
  --connect-timeout 5 --max-time 10 \
  -w 'HTTP_STATUS=%{http_code} CONNECT=%{time_connect}s TLS=%{time_appconnect}s\n' \
  https://192.168.0.254/
```

API v2.0 は `HTTP 401`（認証が必要）、v1.0 は `302` でした。ネットワークの問題ではなく、認証が要る状態です。

## 2.2　認証を確かめる

バージョンの情報を読むだけです。

> **実行先：pve**

```bash
echo "===== TRUENAS API AUTHENTICATION TEST ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 10 \
  --user root \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/system/version

echo "===== API TEST COMPLETED ====="
```

`"TrueNAS-12.0-U8.1"`・`HTTP_STATUS=200` でした。これで SSH を有効にしなくても、Proxmox から API で調べられます。

## 2.3　バックアップのデータセット

> **実行先：pve**

```bash
echo "===== TRUENAS DATASET API RAW STRUCTURE ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 20 \
  --user root \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/dataset |
jq '
  if type == "array" then
    .[] | {
      name,
      mountpoint,
      encrypted,
      encryption,
      encryptionroot,
      key_loaded,
      compression,
      acltype
    }
  else
    .
  end
'
```

| 項目 | 結果 |
|---|---|
| データセット | `backup` |
| マウントポイント | `/mnt/backup` |
| 暗号化 | `false`（暗号化なし） |
| 圧縮 | LZ4 |
| ACL の方式 | NFSV4 |

`key_loaded: false` は暗号化していないためで、鍵が外れているという意味ではありません。最後の `jq` の `parse error` は、curl の `HTTP_STATUS=` の行が JSON の後ろに付いたためで、データセットの情報は取れています。

## 2.4　スナップショットの API を探す

TrueNAS CORE 12.0 では、新しい TrueNAS（SCALE など）で使われる `/pool/snapshot` のパスは無く、`HTTP 404` になります。TrueNAS 自身の OpenAPI の仕様から、スナップショットに関係するパスを取り出します。

> **実行先：pve**

```bash
echo "===== TRUENAS SNAPSHOT API PATH INVENTORY ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  -o /tmp/truenas-openapi.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0

echo
echo "===== SNAPSHOT-RELATED ENDPOINTS ====="
if jq -e '.paths | type == "object"' /tmp/truenas-openapi.json >/dev/null 2>&1; then
  jq -r '
    .paths
    | to_entries[]
    | select(.key | test("snapshot"; "i"))
    | .key as $path
    | .value
    | to_entries[]
    | select(.key | IN("get","post","put","delete"))
    | [
        $path,
        (.key | ascii_upcase),
        (.value.summary // ""),
        (.value.description // "" | split("\n")[0])
      ]
    | @tsv
  ' /tmp/truenas-openapi.json
else
  echo "OPENAPI_JSON_INVALID"
  head -c 1500 /tmp/truenas-openapi.json
  echo
fi

rm -f /tmp/truenas-openapi.json
```

スナップショットの一覧は **`/api/v2.0/zfs/snapshot`**、定期のスナップショットのタスクは **`/api/v2.0/pool/snapshottask`** でした。

## 2.5　いまのスナップショット

> **実行先：pve**

```bash
echo "===== TRUENAS ZFS SNAPSHOT LIST ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  -o /tmp/truenas-snapshots.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/zfs/snapshot

echo
echo "===== RESPONSE STRUCTURE ====="
if jq -e 'type == "array"' /tmp/truenas-snapshots.json >/dev/null 2>&1; then
  jq '{
    total_snapshots: length,
    first_entries: .[:3]
  }' /tmp/truenas-snapshots.json

  echo
  echo "===== BACKUP DATASET SNAPSHOTS ====="
  jq '
    [
      .[]
      | select(
          .dataset == "backup"
          or (.name // "" | startswith("backup@"))
          or (.id // "" | startswith("backup@"))
        )
    ]
  ' /tmp/truenas-snapshots.json
else
  echo "RESPONSE IS NOT A JSON ARRAY"
  head -c 2000 /tmp/truenas-snapshots.json
  echo
fi

rm -f /tmp/truenas-snapshots.json
```

TrueNAS 全体のスナップショットは2件で、`backup/.system/samba4@…`（TrueNAS の中の Samba の管理用）と `boot-pool/ROOT/default`（起動の環境用）でした。**`backup` データセット自体を守るスナップショットはありません。**

## 2.6　いまのスナップショットのタスク

> **実行先：pve**

```bash
echo "===== TRUENAS PERIODIC SNAPSHOT TASKS ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  -o /tmp/truenas-snapshottasks.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/snapshottask

echo
echo "===== TASK CONFIGURATION ====="
if jq -e 'type == "array"' /tmp/truenas-snapshottasks.json >/dev/null 2>&1; then
  jq '
    map({
      id,
      dataset,
      recursive,
      lifetime_value,
      lifetime_unit,
      naming_schema,
      enabled,
      schedule,
      begin,
      end_time: ."end",
      exclude
    })
  ' /tmp/truenas-snapshottasks.json
else
  echo "UNEXPECTED_RESPONSE"
  head -c 2000 /tmp/truenas-snapshottasks.json
  echo
fi

rm -f /tmp/truenas-snapshottasks.json
```

結果は `[]`、つまり定期のスナップショットのタスクは **0件** でした。

> **参考：** タスクの JSON には `end` という項目があり、`jq` の予約語とぶつかります。上のコマンドでは `."end"` と書いて避けています。

いまの状態では、バックアップのファイルを間違えて消したり、暗号化されたり、壊れたりしたときに、TrueNAS の側で前の状態に戻す方法がありません。

# 第3章　スナップショットのタスクを作る

## 3.1　作るときの項目

> **実行先：pve**

```bash
echo "===== TRUENAS PERIODIC SNAPSHOT POST SCHEMA ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  -o /tmp/truenas-openapi.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0

echo
echo "===== POST REQUEST BODY ====="
jq '
  .paths["/pool/snapshottask"].post
  | {
      summary,
      description,
      requestBody,
      responses
    }
' /tmp/truenas-openapi.json

echo
echo "===== REFERENCED SNAPSHOT TASK SCHEMAS ====="
jq '
  .components.schemas
  | with_entries(
      select(.key | test("snapshottask|snapshot_task|periodic"; "i"))
    )
' /tmp/truenas-openapi.json

rm -f /tmp/truenas-openapi.json
```

| 項目 | 意味 |
|---|---|
| `dataset` | 対象のデータセット |
| `recursive` | 子のデータセットも対象にするか |
| `lifetime_value`・`lifetime_unit` | 残す期間 |
| `naming_schema` | スナップショットの名前の形（`%Y %m %d %H %M` が必要） |
| `schedule` | 分・時・日・月・曜日 |
| `enabled` | 有効・無効 |

## 3.2　データセットの階層

`recursive` を有効にすると、子のデータセットも対象になります。範囲を広げすぎないように、階層を確かめます。

> **実行先：pve**

```bash
echo "===== TRUENAS BACKUP DATASET HIERARCHY ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  -o /tmp/truenas-datasets.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/dataset

echo
echo "===== BACKUP DATASET AND CHILD DATASETS ====="
if jq -e 'type == "array"' /tmp/truenas-datasets.json >/dev/null 2>&1; then
  jq '
    [
      .[]
      | select(
          .name == "backup"
          or (.name | startswith("backup/"))
        )
      | {
          name,
          mountpoint,
          type,
          encrypted,
          used,
          available,
          acltype
        }
    ]
    | sort_by(.name)
  ' /tmp/truenas-datasets.json
else
  echo "UNEXPECTED_RESPONSE"
  head -c 2000 /tmp/truenas-datasets.json
  echo
fi

rm -f /tmp/truenas-datasets.json
```

`backup` に子のデータセットは無く、一つのファイルシステムでした。そこで **`backup` だけ・`recursive=false`** にします。

## 3.3　決めたスケジュール

バックアップが 02:00（PostgreSQL）と 03:00（LXC 109）に動くので、そのあとに取ります。

| 種類 | 実行 | 残す期間 | 名前 |
|---|---|---|---|
| 日次 | 毎日 04:00 | 7日 | `daily-%Y-%m-%d_%H-%M` |
| 週次 | 毎週日曜 04:10 | 4週 | `weekly-%Y-%m-%d_%H-%M` |
| 月次 | 毎月1日 04:20 | 3か月 | `monthly-%Y-%m-%d_%H-%M` |

TrueNAS の残す期間と、Proxmox の側のバックアップの世代の管理は、それぞれ別に動きます。なお、同じプールの上のスナップショットは、ディスクの故障や TrueNAS 本体を失ったときの独立したバックアップにはなりません。

## 3.4　日次のタスクを作る

次のコマンドは日次・週次・月次の3件をまとめて登録するものです。

> **実行先：pve**

```bash
echo "===== CREATE DAILY SNAPSHOT TASK ====="
curl -k -sS \
  --connect-timeout 5 --max-time 30 \
  --user root \
  -H 'Content-Type: application/json' \
  -X POST \
  -d '{
    "dataset": "backup",
    "recursive": false,
    "exclude": [],
    "lifetime_value": 7,
    "lifetime_unit": "DAY",
    "naming_schema": "daily-%Y-%m-%d_%H-%M",
    "schedule": {
      "minute": "0",
      "hour": "4",
      "dom": "*",
      "month": "*",
      "dow": "*",
      "begin": "00:00",
      "end": "23:59"
    },
    "allow_empty": false,
    "enabled": true
  }' \
  -o /tmp/truenas-task-daily.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/snapshottask
cat /tmp/truenas-task-daily.json

echo
echo "===== CREATE WEEKLY SNAPSHOT TASK ====="
curl -k -sS \
  --connect-timeout 5 --max-time 30 \
  --user root \
  -H 'Content-Type: application/json' \
  -X POST \
  -d '{
    "dataset": "backup",
    "recursive": false,
    "exclude": [],
    "lifetime_value": 4,
    "lifetime_unit": "WEEK",
    "naming_schema": "weekly-%Y-%m-%d_%H-%M",
    "schedule": {
      "minute": "10",
      "hour": "4",
      "dom": "*",
      "month": "*",
      "dow": "0",
      "begin": "00:00",
      "end": "23:59"
    },
    "allow_empty": false,
    "enabled": true
  }' \
  -o /tmp/truenas-task-weekly.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/snapshottask
cat /tmp/truenas-task-weekly.json

echo
echo "===== CREATE MONTHLY SNAPSHOT TASK ====="
curl -k -sS \
  --connect-timeout 5 --max-time 30 \
  --user root \
  -H 'Content-Type: application/json' \
  -X POST \
  -d '{
    "dataset": "backup",
    "recursive": false,
    "exclude": [],
    "lifetime_value": 3,
    "lifetime_unit": "MONTH",
    "naming_schema": "monthly-%Y-%m-%d_%H-%M",
    "schedule": {
      "minute": "20",
      "hour": "4",
      "dom": "1",
      "month": "*",
      "dow": "*",
      "begin": "00:00",
      "end": "23:59"
    },
    "allow_empty": false,
    "enabled": true
  }' \
  -o /tmp/truenas-task-monthly.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/snapshottask
cat /tmp/truenas-task-monthly.json

echo
echo "===== VERIFY REGISTERED TASKS ====="
curl -k -sS \
  --connect-timeout 5 --max-time 30 \
  --user root \
  -o /tmp/truenas-task-list.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/snapshottask

if jq -e 'type == "array"' /tmp/truenas-task-list.json >/dev/null 2>&1; then
  jq '
    map({
      id,
      dataset,
      recursive,
      lifetime_value,
      lifetime_unit,
      naming_schema,
      schedule,
      enabled,
      allow_empty
    })
  ' /tmp/truenas-task-list.json
else
  echo "TASK_LIST_RESPONSE_INVALID"
  head -c 2000 /tmp/truenas-task-list.json
  echo
fi

rm -f /tmp/truenas-task-daily.json \
      /tmp/truenas-task-weekly.json \
      /tmp/truenas-task-monthly.json \
      /tmp/truenas-task-list.json
```

日次のタスクは ID `1` で作られ（毎日 04:00、7日、`enabled: true`、状態 `PENDING`）ました。

> **注意：** このコマンドは curl を3回続けて実行し、そのたびにパスワードを聞かれます。構築の記録では、まとめて貼り付けたときに入力が乱れ、日次のタスクが2件（ID `1` と `2`）作られ、週次・月次は作られずにシェルが続きの入力を待つ状態（`>`）になりました。その場合は Ctrl+C で止め、重複した方を消してから、週次・月次を1件ずつ作ります。次のコマンドは、定期のタスクの設定（ID `2`）だけを消すもので、スナップショットの本体は消しません。
>
> **実行先：pve**

```bash
echo "===== DELETE DUPLICATE SNAPSHOT TASK ID 2 ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  -X DELETE \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/snapshottask/id/2

echo
echo "===== VERIFY REMAINING SNAPSHOT TASKS ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  https://192.168.0.254/api/v2.0/pool/snapshottask |
jq -r '.[] | [
  "ID=\(.id)",
  "NAME=\(.naming_schema)",
  "HOUR=\(.schedule.hour)",
  "MINUTE=\(.schedule.minute)",
  "ENABLED=\(.enabled)"
] | join(" ")'
```

## 3.5　週次のタスクを作る

> **実行先：pve**

```bash
echo "===== CREATE WEEKLY SNAPSHOT TASK ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  -X POST \
  -H 'Content-Type: application/json' \
  --data-binary '{"dataset":"backup","recursive":false,"exclude":[],"lifetime_value":4,"lifetime_unit":"WEEK","naming_schema":"weekly-%Y-%m-%d_%H-%M","schedule":{"minute":"10","hour":"4","dom":"*","month":"*","dow":"0","begin":"00:00","end":"23:59"},"allow_empty":false,"enabled":true}' \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/snapshottask
```

ID `3`（毎週日曜 04:10、4週、`recursive: false`、`PENDING`）で作られました。

## 3.6　月次のタスクを作る

> **実行先：pve**

```bash
echo "===== CREATE MONTHLY SNAPSHOT TASK ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  -X POST \
  -H 'Content-Type: application/json' \
  --data-binary '{"dataset":"backup","recursive":false,"exclude":[],"lifetime_value":3,"lifetime_unit":"MONTH","naming_schema":"monthly-%Y-%m-%d_%H-%M","schedule":{"minute":"20","hour":"4","dom":"1","month":"*","dow":"*","begin":"00:00","end":"23:59"},"allow_empty":false,"enabled":true}' \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/snapshottask
```

ID `4`（毎月1日 04:20、3か月、`recursive: false`、`PENDING`）で作られました。

## 3.7　全部を確かめる

> **実行先：pve**

```bash
echo "===== VERIFY ALL TRUENAS SNAPSHOT TASKS ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  -o /tmp/truenas-snapshottasks-final.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/snapshottask

echo
echo "===== TASK CONFIGURATION ====="
jq -r '.[] | [
  "ID=\(.id)",
  "DATASET=\(.dataset)",
  "NAME=\(.naming_schema)",
  "SCHEDULE=\(.schedule.dow) DOM=\(.schedule.dom) \(.schedule.hour):\(.schedule.minute)",
  "RETENTION=\(.lifetime_value) \(.lifetime_unit)",
  "RECURSIVE=\(.recursive)",
  "ENABLED=\(.enabled)",
  "STATE=\(.state.state)"
] | join(" | ")' /tmp/truenas-snapshottasks-final.json

echo
echo "===== TASK COUNT ====="
jq 'length' /tmp/truenas-snapshottasks-final.json
```

| 種類 | 実行 | 残す期間 | ID |
|---|---|---|---|
| 日次 | 毎日 04:00 | 7日 | 1 |
| 週次 | 毎週日曜 04:10 | 4週 | 3 |
| 月次 | 毎月1日 04:20 | 3か月 | 4 |

`HTTP 200`、登録は3件で重複はありません。すべて `dataset: backup`・`recursive: false`・`enabled: true`・空のスナップショットを作らない（`allow_empty: false`）・状態 `PENDING` です。

# 第4章　最初の実行の前の点検

## 4.1　バックアップと保存先

> **実行先：pve**

```bash
echo "===== 1. NFS MOUNT ====="
findmnt -T /mnt/pve/backup -o TARGET,SOURCE,FSTYPE,OPTIONS

echo
echo "===== 2. POSTGRESQL BACKUP GENERATIONS ====="
find /mnt/pve/backup/postgresql -maxdepth 2 -type d \
  \( -path '*/daily/*' -o -path '*/weekly/*' -o -path '*/monthly/*' \) \
  -printf '%TY-%Tm-%Td %TH:%TM %p\n' 2>/dev/null | sort

echo
echo "===== POSTGRESQL CHECKSUM VERIFICATION ====="
for f in /mnt/pve/backup/postgresql/daily/*/SHA256SUMS; do
  if [ -f "$f" ]; then
    echo "--- $f ---"
    (cd "$(dirname "$f")" && sha256sum -c SHA256SUMS)
  fi
done

echo
echo "===== 3. LXC 109 BACKUP FILES ====="
ls -lh /mnt/pve/backup/dump/vzdump-lxc-109-* 2>/dev/null

echo
echo "===== LXC 109 ARCHIVE INTEGRITY ====="
for f in /mnt/pve/backup/dump/vzdump-lxc-109-*.tar.zst; do
  if [ -f "$f" ]; then
    echo "--- $f ---"
    zstd -t "$f"
    echo "ZSTD_EXIT=$?"
  fi
done

echo
echo "===== 4. TRUENAS ZFS SNAPSHOTS ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  https://192.168.0.254/api/v2.0/zfs/snapshot |
jq -r '.[] | [
  "NAME=\(.name)",
  "CREATED=\(.creation // "unknown")",
  "REFER=\(.refer // "unknown")"
] | join(" | ")'
```

NFS のマウントは正常で、PostgreSQL のバックアップは SHA-256 が21項目すべて `OK`、LXC 109 のアーカイブは `zstd -t` が `0` でした。`backup` データセットのスナップショットはまだありませんが、最初の定期の実行の前なので正常です。

## 4.2　タイマー・ジョブ・マウント

> **実行先：pve**

```bash
echo "===== SYSTEM TIME ====="
date '+%Y-%m-%d %H:%M:%S %Z'

echo
echo "===== POSTGRESQL BACKUP TIMER ====="
systemctl is-enabled pg-logical-backup.timer
systemctl is-active pg-logical-backup.timer
systemctl list-timers pg-logical-backup.timer --all

echo
echo "===== POSTGRESQL BACKUP SERVICE ====="
systemctl show pg-logical-backup.service \
  -p LoadState -p ActiveState -p SubState -p Result -p ExecStart

echo
echo "===== PROXMOX LXC 109 BACKUP JOB ====="
pvesh get /cluster/backup/lxc109-daily --output-format json |
jq '{id,enabled,schedule,storage,vmid,mode,compress,prune-backups,repeat-missed}'

echo
echo "===== NFS MOUNT UNIT ====="
systemctl is-enabled mnt-pve-backup.mount
systemctl is-active mnt-pve-backup.mount
systemctl show mnt-pve-backup.mount \
  -p What -p Where -p Type -p ActiveState -p SubState -p NeedDaemonReload

echo
echo "===== NEXT BACKUP CALENDAR TIMES ====="
systemd-analyze calendar '*-*-* 02:00:00'
systemd-analyze calendar '*-*-* 03:00:00'
```

```bash
echo "===== VERIFY LXC 109 BACKUP JOB ====="
pvesh get /cluster/backup/lxc109-daily --output-format json |
jq '{
  id: .id,
  enabled: .enabled,
  schedule: .schedule,
  storage: .storage,
  vmid: .vmid,
  mode: .mode,
  compress: .compress,
  retention: .["prune-backups"],
  repeat_missed: .["repeat-missed"]
}'
```

| 項目 | 結果 |
|---|---|
| PostgreSQL のタイマー | `enabled`・`active`、次は11月23日 02:00 |
| マウントのユニット | `enabled`・`active`・`mounted` |
| `lxc109-daily` | `enabled: 1`、`*-*-* 03:00:00`、`truenas-backup`、snapshot、zstd、日次7・週次4・月次3 |

# おわりに

第42部で、バックアップを読める人を root に限り、TrueNAS の側でも世代を残すようにしました。

| 項目 | 結果 |
|---|---|
| PostgreSQL のバックアップ | `0700`・`0600`（変えていない） |
| LXC のバックアップ | `dump/` を `0700` にした |
| TrueNAS の操作 | Proxmox から HTTPS の API（SSH は無効のまま） |
| データセット `backup` | 暗号化なし・LZ4・NFSV4 の ACL・子のデータセットなし |
| スナップショットのタスク | 日次（ID 1）・週次（ID 3）・月次（ID 4） |
| まだのこと | 11月23日の定期の実行の結果を確かめる |

次の第43部では、11月23日の定期の実行を確かめます。そこで、LXC 109 のバックアップの失敗と、Proxmox の再起動のあとに NFS がマウントされない問題が見つかり、それぞれを直します。
