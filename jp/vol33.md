---
title: "AI自律型サイバー防御システム 構築マニュアル 第2巻"
subtitle: "第33部　Collectorの状態をPrometheusで監視する"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第33部です。第32部までで、Collector がログの切り替えで止まらないようにし、欠けていたイベントも復旧しました。ここでは、Collector が止まったり読み遅れたりしたときに気づけるよう、**Collector の状態を Prometheus で見張る仕組み**を作ります。

新しい監視の仕組みは入れず、すでにあるものを使います。

- VM 220 で動いている **Node Exporter**（`192.168.0.220:9100`）の **Textfile Collector**（決まったディレクトリに置いた `.prom` ファイルの数値を公開する機能）
- LXC 103（`lxc-prometheus`）の **Prometheus 3.12.0**。すでに `security-core` という job 名で VM 220 の Node Exporter を集めている

作るものは次のとおりです。

1. Collector の状態から数値だけを取り出して `.prom` ファイルに書くスクリプト（root で動かす）
2. それを15秒ごとに動かす systemd のサービスとタイマー
3. Prometheus のアラートのルール（9個）

Collector の状態ファイル（`state.json`）は `wazuh-collector` だけが読み書きできる作り（ディレクトリ `0700`、ファイル `0600`）です。この制限は変えず、Node Exporter（`prometheus` のユーザー）には数値だけを書いたファイルを読ませます。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 220**：security-core（root）
  - **pve**：Proxmox のホスト（root）。LXC 103（`lxc-prometheus`、192.168.0.197）の中のコマンドは `pct exec 103 -- bash -lc '…'` で実行します

# 第1章　いまある監視の仕組みを調べる

## 1.1　サービスとタイマー

> **実行先：VM 220**

```bash
echo "===== MONITORING SERVICES ====="
systemctl list-units --type=service --all --no-pager | grep -Ei 'wazuh|prometheus|victoria|grafana|node.exporter|zabbix|monitor' || true

echo "===== SYSTEMD TIMERS ====="
systemctl list-timers --all --no-pager

echo "===== COLLECTOR SERVICE CONFIG ====="
systemctl show wazuh-collector.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts \
  -p Restart -p RestartUSec -p StartLimitBurst -p StartLimitIntervalUSec
```

| 項目 | 状態 |
|---|---|
| Collector | `active` / `running`、再起動 0 回 |
| 自動の再起動 | `Restart=always`、10秒に5回まで |
| Node Exporter | 動いている |
| AI Defense Relay | 動いている |

## 1.2　待ち受けのポート

```bash
echo "===== NODE EXPORTER ====="
systemctl status prometheus-node-exporter.service --no-pager -l

echo "===== AI DEFENSE RELAY ====="
systemctl status ai-defense-relay.service --no-pager -l

echo "===== LISTENING PORTS ====="
ss -lntp | grep -E ':(9100|9200|5601|8000|9090|9187)\b' || true
```

Node Exporter は `192.168.0.220:9100`、Relay は `192.168.0.220:8765`、Wazuh Indexer は `127.0.0.1:9200` で待ち受けていました。

## 1.3　Relay の `/health`

Relay の `/health` で Collector の状態も見られるかを確かめます。

```bash
echo "===== RELAY ROUTES AND HEALTH FUNCTIONS ====="
grep -nE '(^@app|@.*route|def health|def metrics|health|metrics|prometheus|8765)' \
  /opt/ai-defense-relay/relay.py
```

```bash
sed -n '1,150p' /opt/ai-defense-relay/relay.py
```

`/health` は、次の決まった答えを返すだけでした。

```json
{"status": "ok"}
```

Relay 自身が答えていることしかわからず、Collector や PostgreSQL の状態はわかりません。Relay は変えず、Node Exporter を使うことにします。

## 1.4　Node Exporter の設定

```bash
echo "===== NODE EXPORTER UNIT ====="
systemctl cat prometheus-node-exporter.service

echo "===== NODE EXPORTER COMMAND LINE ====="
tr '\0' ' ' < /proc/806/cmdline
echo

echo "===== TEXTFILE COLLECTOR DIRECTORIES ====="
find /etc/prometheus /var/lib/prometheus \
  -maxdepth 3 -type d -iname '*textfile*' -print 2>/dev/null
```

（`806` は、1.2 で表示された Node Exporter の PID です。）

```bash
echo "===== EXPORTER DEFAULT CONFIG ====="
cat /etc/default/prometheus-node-exporter

echo "===== PROMETHEUS DIRECTORIES ====="
ls -ld /etc/prometheus /var/lib/prometheus 2>&1

echo "===== EXPORTER USER ====="
id prometheus

echo "===== COLLECTOR STATE PERMISSIONS ====="
stat -c '%A %U:%G %n' \
  /var/lib/wazuh-collector \
  /var/lib/wazuh-collector/state.json
```

Node Exporter は `prometheus` のユーザーで動いています。Collector の状態ファイルは `drwx------ wazuh-collector:wazuh-collector`（ディレクトリ）・`-rw------- wazuh-collector:wazuh-collector`（ファイル）で、Node Exporter からは直接読めません。

```bash
echo "===== NODE EXPORTER VERSION ====="
/usr/bin/prometheus-node-exporter --version

echo "===== TEXTFILE COLLECTOR OPTION ====="
/usr/bin/prometheus-node-exporter --help 2>&1 | grep -A3 -B2 textfile

echo "===== PROMETHEUS DATA DIRECTORY ====="
find /var/lib/prometheus -maxdepth 3 -printf '%M %u:%g %p\n'
```

Node Exporter は 1.7.0 で、Textfile Collector はもともと有効でした。読み込むディレクトリは `/var/lib/prometheus/node-exporter` で、`apt.prom`・`nvme.prom`・`smartmon.prom` がすでに置かれていました。Node Exporter を再起動しなくても、ここにファイルを置けば数値を足せます。

## 1.5　権限を確かめる

```bash
echo "===== TEXTFILE DIRECTORY PERMISSIONS ====="
namei -l /var/lib/prometheus/node-exporter

echo "===== EXISTING METRIC FILES ====="
ls -l /var/lib/prometheus/node-exporter/

echo "===== NODE EXPORTER TEXTFILE METRICS ====="
curl -fsS http://192.168.0.220:9100/metrics \
  | grep -E '^(node_textfile_|node_scrape_collector_success)' \
  | head -40

echo "===== COLLECTOR STATE FILE METADATA ====="
stat -c 'mtime=%y size=%s mode=%a owner=%U:%G' \
  /var/lib/wazuh-collector/state.json
```

```bash
echo "===== PROMETHEUS READ ACCESS ====="
runuser -u prometheus -- test -r /var/lib/prometheus/node-exporter/apt.prom
echo "EXISTING_METRIC_READ_EXIT=$?"

echo "===== PROMETHEUS DIRECTORY ACCESS ====="
runuser -u prometheus -- test -x /var/lib/prometheus/node-exporter
echo "DIRECTORY_TRAVERSE_EXIT=$?"

echo "===== METRIC DIRECTORY WRITE ACCESS ====="
runuser -u prometheus -- test -w /var/lib/prometheus/node-exporter
echo "DIRECTORY_WRITE_EXIT=$?"
```

結果は `0`（読める）・`0`（通れる）・`1`（書けない）でした。Node Exporter に書き込みの権限を与えずに、root が書いたファイルを読ませられます。

## 1.6　Collector のユニットと状態ファイルの形

状態ファイルの値は表示せず、形だけを確かめます。

```bash
echo "===== COLLECTOR UNIT ====="
systemctl cat wazuh-collector.service

echo "===== STATE JSON STRUCTURE ====="
python3 -c '
import json
p="/var/lib/wazuh-collector/state.json"
with open(p) as f:
    d=json.load(f)
print("keys:", sorted(d.keys()))
print("inode_type:", type(d.get("inode")).__name__)
print("offset_type:", type(d.get("offset")).__name__)
print("inode_positive:", isinstance(d.get("inode"), int) and d["inode"] > 0)
print("offset_nonnegative:", isinstance(d.get("offset"), int) and d["offset"] >= 0)
'
```

```text
keys: ['inode', 'offset']
inode_type: int
offset_type: int
inode_positive: True
offset_nonnegative: True
```

# 第2章　数値を書き出すスクリプト

## 2.1　出す数値

| メトリクス | 内容 |
|---|---|
| `wazuh_collector_service_up` | Collector が動いているか（1/0） |
| `wazuh_collector_restarts_total` | systemd による再起動の回数 |
| `wazuh_collector_state_valid` | 状態ファイルが正しい形か（1/0） |
| `wazuh_collector_inode_match` | 状態ファイルの inode が今の `alerts.json` と同じか（1/0） |
| `wazuh_collector_unread_bytes` | 読み残しのバイト数（わからないときは -1） |
| `wazuh_collector_state_mtime_seconds` | 状態ファイルの更新時刻 |

アラートの中身、IP アドレス、接続の情報は出しません。一時ファイルに書いてから置き換え（`os.replace`）、途中で失敗したら古い `.prom` も消して、正常の値が残らないようにします。

## 2.2　スクリプトを作る

構築時は、実行の前に承認を取りました。

> **実行先：VM 220**

```bash
cat > /usr/local/sbin/wazuh-collector-metrics.py <<'PY'
#!/usr/bin/python3
import json
import os
import subprocess
import tempfile
import time
from pathlib import Path

STATE = Path("/var/lib/wazuh-collector/state.json")
ALERTS = Path("/var/ossec/logs/alerts/alerts.json")
OUTPUT_DIR = Path("/var/lib/prometheus/node-exporter")
OUTPUT = OUTPUT_DIR / "wazuh_collector.prom"

def systemd_status():
    result = subprocess.run(
        [
            "/usr/bin/systemctl", "show", "wazuh-collector.service",
            "-p", "ActiveState", "-p", "SubState", "-p", "NRestarts",
        ],
        capture_output=True, text=True, timeout=5, check=True
    )
    values = {}
    for line in result.stdout.splitlines():
        if "=" in line:
            key, value = line.split("=", 1)
            values[key] = value

    active = int(
        values.get("ActiveState") == "active"
        and values.get("SubState") == "running"
    )
    restarts = int(values["NRestarts"])
    return active, restarts

def build_metrics():
    service_up, restarts = systemd_status()

    state_valid = 0
    inode_match = 0
    unread_bytes = -1
    state_mtime = 0

    try:
        with STATE.open("r", encoding="utf-8") as handle:
            state = json.load(handle)

        if (
            isinstance(state, dict)
            and set(state) == {"inode", "offset"}
            and isinstance(state["inode"], int)
            and not isinstance(state["inode"], bool)
            and state["inode"] > 0
            and isinstance(state["offset"], int)
            and not isinstance(state["offset"], bool)
            and state["offset"] >= 0
        ):
            state_valid = 1
            state_mtime = STATE.stat().st_mtime
            alert_stat = ALERTS.stat()

            if state["inode"] == alert_stat.st_ino:
                inode_match = 1
                if state["offset"] <= alert_stat.st_size:
                    unread_bytes = alert_stat.st_size - state["offset"]
                else:
                    state_valid = 0
                    inode_match = 0
                    unread_bytes = -1
    except (OSError, ValueError, TypeError, KeyError):
        pass

    lines = [
        "# HELP wazuh_collector_service_up Collector service running state.",
        "# TYPE wazuh_collector_service_up gauge",
        f"wazuh_collector_service_up {service_up}",
        "# HELP wazuh_collector_restarts_total systemd collector restart count.",
        "# TYPE wazuh_collector_restarts_total gauge",
        f"wazuh_collector_restarts_total {restarts}",
        "# HELP wazuh_collector_state_valid Collector state file validity.",
        "# TYPE wazuh_collector_state_valid gauge",
        f"wazuh_collector_state_valid {state_valid}",
        "# HELP wazuh_collector_inode_match State inode matches current alert file.",
        "# TYPE wazuh_collector_inode_match gauge",
        f"wazuh_collector_inode_match {inode_match}",
        "# HELP wazuh_collector_unread_bytes Unread bytes; -1 means unavailable.",
        "# TYPE wazuh_collector_unread_bytes gauge",
        f"wazuh_collector_unread_bytes {unread_bytes}",
        "# HELP wazuh_collector_state_mtime_seconds State file modification time.",
        "# TYPE wazuh_collector_state_mtime_seconds gauge",
        f"wazuh_collector_state_mtime_seconds {state_mtime}",
    ]
    return "\n".join(lines) + "\n"

def main():
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    content = build_metrics()
    fd, temporary = tempfile.mkstemp(
        prefix=".wazuh_collector.", suffix=".tmp", dir=OUTPUT_DIR
    )
    try:
        os.fchmod(fd, 0o644)
        with os.fdopen(fd, "w", encoding="utf-8") as handle:
            handle.write(content)
            handle.flush()
            os.fsync(handle.fileno())
        os.replace(temporary, OUTPUT)
        directory_fd = os.open(OUTPUT_DIR, os.O_RDONLY | os.O_DIRECTORY)
        try:
            os.fsync(directory_fd)
        finally:
            os.close(directory_fd)
    except Exception:
        try:
            os.unlink(temporary)
        except FileNotFoundError:
            pass
        try:
            OUTPUT.unlink()
        except FileNotFoundError:
            pass
        raise

if __name__ == "__main__":
    main()
PY
chmod 0755 /usr/local/sbin/wazuh-collector-metrics.py
python3 -m py_compile /usr/local/sbin/wazuh-collector-metrics.py
echo "SCRIPT_SYNTAX_EXIT=$?"
stat -c '%A %U:%G %n' /usr/local/sbin/wazuh-collector-metrics.py
```

`SCRIPT_SYNTAX_EXIT=0`、`-rwxr-xr-x root:root` でした。

## 2.3　一度だけ動かす

```bash
python3 /usr/local/sbin/wazuh-collector-metrics.py
echo "SCRIPT_EXIT=$?"
echo "===== METRICS FILE ====="
stat -c '%A %U:%G size=%s %n' /var/lib/prometheus/node-exporter/wazuh_collector.prom
cat /var/lib/prometheus/node-exporter/wazuh_collector.prom
echo "===== PROMETHEUS READ ACCESS ====="
runuser -u prometheus -- test -r /var/lib/prometheus/node-exporter/wazuh_collector.prom
echo "PROMETHEUS_READ_EXIT=$?"
```

`wazuh_collector_service_up 1`、`restarts_total 0`、`state_valid 1`、`inode_match 1`、`unread_bytes 0` が書かれ、`prometheus` のユーザーで読めました（`PROMETHEUS_READ_EXIT=0`）。

# 第3章　15秒ごとに動かす

## 3.1　サービス

root で動かしますが、読めるところと書けるところを絞ります（状態ファイルとアラートのディレクトリは読み取りだけ、書けるのは `.prom` のディレクトリだけ）。

```bash
cat > /etc/systemd/system/wazuh-collector-metrics.service <<'EOF'
[Unit]
Description=Export Wazuh Collector metrics for Node Exporter
After=network-online.target

[Service]
Type=oneshot
User=root
Group=root
UMask=0022
ExecStart=/usr/bin/python3 /usr/local/sbin/wazuh-collector-metrics.py

NoNewPrivileges=true
PrivateTmp=true
PrivateDevices=true
ProtectSystem=strict
ProtectHome=true
ProtectKernelTunables=true
ProtectKernelModules=true
ProtectControlGroups=true
ProtectHostname=true
ProtectClock=true
RestrictSUIDSGID=true
LockPersonality=true
MemoryDenyWriteExecute=true
RestrictAddressFamilies=AF_UNIX

ReadOnlyPaths=/var/lib/wazuh-collector
ReadOnlyPaths=/var/ossec/logs/alerts
ReadWritePaths=/var/lib/prometheus/node-exporter

[Install]
WantedBy=multi-user.target
EOF

systemd-analyze verify /etc/systemd/system/wazuh-collector-metrics.service
echo "VERIFY_EXIT=$?"
```

## 3.2　タイマー

```bash
cat > /etc/systemd/system/wazuh-collector-metrics.timer <<'EOF'
[Unit]
Description=Periodic Wazuh Collector metrics update

[Timer]
OnBootSec=30s
OnUnitActiveSec=15s
AccuracySec=1s
Unit=wazuh-collector-metrics.service

[Install]
WantedBy=timers.target
EOF

systemd-analyze verify /etc/systemd/system/wazuh-collector-metrics.timer
echo "VERIFY_EXIT=$?"
```

どちらも `VERIFY_EXIT=0` でした。

## 3.3　有効にする

```bash
systemctl daemon-reload
systemctl enable --now wazuh-collector-metrics.timer
echo "ENABLE_EXIT=$?"
echo "===== TIMER STATUS ====="
systemctl status wazuh-collector-metrics.timer --no-pager -l
echo "===== NEXT ACTIVATION ====="
systemctl list-timers wazuh-collector-metrics.timer --no-pager
```

```bash
echo "===== METRICS SERVICE ====="
systemctl status wazuh-collector-metrics.service --no-pager -l
echo "===== TIMER PROPERTIES ====="
systemctl show wazuh-collector-metrics.timer \
  -p ActiveState -p SubState -p LastTriggerUSec \
  -p NextElapseUSecRealtime -p NextElapseUSecMonotonic
echo "===== RECENT JOURNAL ====="
journalctl -u wazuh-collector-metrics.service -n 20 --no-pager
```

サービスは `status=0/SUCCESS` で終わり、タイマーは `active (waiting)` でした。

> **メモ**：`systemctl list-timers` の次の実行時刻が `-` と出ることがあります。`OnUnitActiveSec` は前回の実行からの時間で決まる（単調時計の）ため、`NextElapseUSecRealtime` は空になり、`NextElapseUSecMonotonic` のほうに入ります。異常ではありません。

## 3.4　Node Exporter から見えるか

```bash
echo "===== TIMER SCHEDULE ====="
systemctl list-timers --all wazuh-collector-metrics.timer --no-pager
echo "===== NODE EXPORTER METRICS ====="
curl -fsS http://192.168.0.220:9100/metrics \
  | grep -E '^wazuh_collector_|^node_scrape_collector_success\{collector="textfile"\}'
echo "===== METRICS FILE TIME ====="
stat -c '%y %A %U:%G %n' /var/lib/prometheus/node-exporter/wazuh_collector.prom
```

Node Exporter の `/metrics` に `wazuh_collector_` の数値が出て、`node_scrape_collector_success{collector="textfile"}` は 1 でした。`.prom` ファイルも15秒ごとに書き換わっていました。

# 第4章　Prometheus に取り込む

## 4.1　Prometheus の場所

Prometheus は Proxmox の LXC 103 で動いています。Proxmox のホスト（`root@pve`）で Prometheus のコマンドを直接実行しても、設定ファイルや `promtool` は見つかりません。LXC の一覧で確かめます。

> **実行先：pve**

```bash
pct list
```

LXC 103 が `lxc-prometheus` でした。

## 4.2　収集の設定

```bash
pct exec 103 -- bash -lc '
echo "===== PROMETHEUS SERVICE ====="
systemctl is-active prometheus
echo "===== PROMETHEUS CONFIG ====="
grep -n -B 8 -A 12 "192.168.0.220:9100" /etc/prometheus/prometheus.yml
echo "===== CONFIG VALIDATION ====="
promtool check config /etc/prometheus/prometheus.yml
'
```

Prometheus は動いていて、`192.168.0.220:9100` はすでに job `security-core` として登録されていました。設定の検査も `SUCCESS` です。Prometheus の設定は変えなくても、新しい数値は取り込まれます。

```bash
pct exec 103 -- bash -lc '
for metric in \
  wazuh_collector_service_up \
  wazuh_collector_restarts_total \
  wazuh_collector_state_valid \
  wazuh_collector_inode_match \
  wazuh_collector_unread_bytes
do
  echo "===== $metric ====="
  curl -fsS --get http://127.0.0.1:9090/api/v1/query \
    --data-urlencode "query=$metric"
  echo
done
'
```

5つとも `job="security-core"`・`instance="192.168.0.220:9100"` のラベルで取り込まれていました。

## 4.3　いまのアラートの設定

```bash
pct exec 103 -- bash -lc '
echo "===== RULE FILE CONFIGURATION ====="
grep -n -A 8 -B 3 "rule_files:" /etc/prometheus/prometheus.yml
echo "===== EXISTING RULE FILES ====="
find /etc/prometheus -maxdepth 3 -type f \
  \( -name "*.yml" -o -name "*.yaml" \) -printf "%p\n"
echo "===== ALERTMANAGER SERVICE ====="
systemctl is-active prometheus-alertmanager 2>/dev/null || true
echo "===== ALERTMANAGER TARGET CONFIG ====="
grep -n -A 8 -B 3 "alertmanagers:" /etc/prometheus/prometheus.yml
'
```

`rule_files` はコメントのまま（ルールなし）で、Alertmanager も動いていませんでした。ルールを足せば、Prometheus の画面でアラートを見られます（メールなどへの通知は、Alertmanager を設定するまでは届きません。今回は通知の設定はしません）。

# 第5章　アラートのルール

## 5.1　作る前の確認

構築時は、ルールを足す前に承認を取りました。

```bash
pct exec 103 -- bash -lc '
echo "===== PROMETHEUS VERSION ====="
prometheus --version
echo "===== GLOBAL CONFIG ====="
sed -n "1,24p" /etc/prometheus/prometheus.yml
echo "===== RULE DIRECTORY ====="
ls -ld /etc/prometheus /etc/prometheus/rules 2>&1
echo "===== TARGET TEXTFILE METRICS ====="
curl -fsS http://192.168.0.220:9100/metrics \
  | grep -E "^node_textfile_mtime_seconds|^wazuh_collector_"
echo "===== RULE FILE COLLISION ====="
ls -l /etc/prometheus/rules/wazuh-collector-alerts.yml 2>&1
'
```

Prometheus は 3.12.0、評価の間隔は15秒でした。`/etc/prometheus/rules` はまだなく、同じ名前のファイルもありません。

## 5.2　ルールのファイル

| アラート | 条件 |
|---|---|
| `WazuhCollectorDown` | Collector が1分以上止まっている |
| `WazuhCollectorStateInvalid` | 状態ファイルが正しくない状態が1分以上 |
| `WazuhCollectorInodeMismatch` | inode が合わない状態が1分以上 |
| `WazuhCollectorBacklog` | 読み残しが 1MiB を超えた状態が2分以上 |
| `WazuhCollectorRestarted` | 5分のあいだに再起動の回数が増えた |
| `WazuhCollectorMetricsStale` | `.prom` が60秒以上書き換わっていない |
| `WazuhCollectorMetricsMissing` | Collector の数値が1分以上届かない |
| `SecurityCoreNodeExporterDown` | Node Exporter から1分以上集められない |
| `SecurityCoreTargetMissing` | 収集先 `security-core` そのものが1分以上ない |

> **実行先：pve**

```bash
pct exec 103 -- bash -lc '
install -d -o root -g root -m 0755 /etc/prometheus/rules

cat > /etc/prometheus/rules/wazuh-collector-alerts.yml <<'"'"'EOF'"'"'
groups:
  - name: wazuh-collector
    interval: 15s
    rules:
      - alert: WazuhCollectorDown
        expr: wazuh_collector_service_up{job="security-core"} == 0
        for: 1m
        labels:
          severity: critical
          component: wazuh-collector
        annotations:
          summary: "Wazuh Collector is not running"
          description: "The Wazuh Collector service has been down for at least 1 minute."

      - alert: WazuhCollectorStateInvalid
        expr: wazuh_collector_state_valid{job="security-core"} == 0
        for: 1m
        labels:
          severity: critical
          component: wazuh-collector
        annotations:
          summary: "Wazuh Collector state is invalid"
          description: "The Collector state file or its position validation has failed."

      - alert: WazuhCollectorInodeMismatch
        expr: wazuh_collector_inode_match{job="security-core"} == 0
        for: 1m
        labels:
          severity: warning
          component: wazuh-collector
        annotations:
          summary: "Wazuh alert file inode mismatch"
          description: "The Collector state inode does not match the current alerts.json inode."

      - alert: WazuhCollectorBacklog
        expr: wazuh_collector_unread_bytes{job="security-core"} > 1048576
        for: 2m
        labels:
          severity: warning
          component: wazuh-collector
        annotations:
          summary: "Wazuh Collector backlog is growing"
          description: "Unread alert data exceeds 1 MiB for at least 2 minutes."

      - alert: WazuhCollectorRestarted
        expr: increase(wazuh_collector_restarts_total{job="security-core"}[5m]) > 0
        for: 0m
        labels:
          severity: warning
          component: wazuh-collector
        annotations:
          summary: "Wazuh Collector restarted"
          description: "The systemd restart counter increased during the last 5 minutes."

      - alert: WazuhCollectorMetricsStale
        expr: time() - node_textfile_mtime_seconds{job="security-core",file="/var/lib/prometheus/node-exporter/wazuh_collector.prom"} > 60
        for: 0m
        labels:
          severity: critical
          component: wazuh-collector
        annotations:
          summary: "Wazuh Collector metrics file is stale"
          description: "The Collector metrics textfile has not been updated for more than 60 seconds."

      - alert: WazuhCollectorMetricsMissing
        expr: absent(wazuh_collector_service_up{job="security-core"})
        for: 1m
        labels:
          severity: critical
          component: wazuh-collector
        annotations:
          summary: "Wazuh Collector metrics are missing"
          description: "Prometheus has not received the Collector service metric for at least 1 minute."

      - alert: SecurityCoreNodeExporterDown
        expr: up{job="security-core"} == 0
        for: 1m
        labels:
          severity: critical
          component: node-exporter
        annotations:
          summary: "Security-core Node Exporter is unreachable"
          description: "Prometheus cannot scrape security-core Node Exporter."

      - alert: SecurityCoreTargetMissing
        expr: absent(up{job="security-core"})
        for: 1m
        labels:
          severity: critical
          component: node-exporter
        annotations:
          summary: "Security-core scrape target is missing"
          description: "The security-core scrape target is absent from Prometheus."
EOF

echo "===== FILE PERMISSIONS ====="
stat -c "%A %U:%G %n" /etc/prometheus/rules/wazuh-collector-alerts.yml
echo "===== RULE FILE ====="
cat /etc/prometheus/rules/wazuh-collector-alerts.yml
'
```

ファイルは `root:root`・`0644` で作られました。

## 5.3　ルールの検査

> **注意**：`pct exec 103 -- promtool …` のように直接実行すると、`promtool` が PATH から見つからず `Failed to exec "promtool"`（終了コード 127）になります。`bash -lc` を通して実行します。

```bash
pct exec 103 -- bash -lc '
echo "===== PROMTOOL PATH ====="
command -v promtool
echo "===== RULE VALIDATION ====="
promtool check rules /etc/prometheus/rules/wazuh-collector-alerts.yml
echo "RULE_CHECK_EXIT=$?"
'
```

`SUCCESS: 9 rules found`、`RULE_CHECK_EXIT=0` でした。

## 5.4　Prometheus の設定に登録する

設定ファイルをバックアップしてから、コメントになっている `rule_files` の部分だけを置き換えます。置き換える場所がちょうど1か所でなければ、何もしません。

```bash
pct exec 103 -- bash -lc '
cp -a /etc/prometheus/prometheus.yml \
  /etc/prometheus/prometheus.yml.pre-wazuh-rules-20261122

python3 - <<'"'"'PY'"'"'
from pathlib import Path

path = Path("/etc/prometheus/prometheus.yml")
content = path.read_text()

old = """rule_files:
  # - "first_rules.yml"
  # - "second_rules.yml"
"""
new = """rule_files:
  - "/etc/prometheus/rules/*.yml"
"""

if content.count(old) != 1:
    print("CONFIG_EDIT_ABORTED: expected rule_files block not found exactly once")
else:
    path.write_text(content.replace(old, new, 1))
    print("CONFIG_EDIT: SUCCESS")
PY

echo "===== CONFIG VALIDATION ====="
promtool check config /etc/prometheus/prometheus.yml
echo "CONFIG_CHECK_EXIT=$?"
echo "===== RULE VALIDATION ====="
promtool check rules /etc/prometheus/rules/wazuh-collector-alerts.yml
echo "RULE_CHECK_EXIT=$?"
echo "===== RULE FILE REGISTRATION ====="
grep -n -A 3 "^rule_files:" /etc/prometheus/prometheus.yml
'
```

`CONFIG_EDIT: SUCCESS` で、設定とルールの検査はどちらも `SUCCESS` でした。`rule_files:` の下は `- "/etc/prometheus/rules/*.yml"` になりました。

## 5.5　再起動せずに読み込ませる

```bash
pct exec 103 -- bash -lc '
echo "===== RELOAD CAPABILITY ====="
systemctl show prometheus -p CanReload -p ExecReload -p ActiveState -p MainPID
echo "===== SERVICE UNIT ====="
systemctl cat prometheus
'
```

`CanReload=yes` で、`ExecReload=/bin/kill -HUP $MAINPID`（SIGHUP を送る）でした。

```bash
pct exec 103 -- bash -lc '
systemctl reload prometheus
echo "RELOAD_EXIT=$?"
echo "===== SERVICE STATUS ====="
systemctl is-active prometheus
echo "===== PROMETHEUS PID ====="
systemctl show prometheus -p MainPID
echo "===== RECENT LOG ====="
journalctl -u prometheus -n 15 --no-pager
'
```

Prometheus は `active` のままで、PID も `98` のまま変わらず、ログに `Completed loading of configuration file` が出ました。

## 5.6　ルールが登録されたか

```bash
pct exec 103 -- bash -lc '
echo "===== LOADED RULES ====="
curl -fsS http://127.0.0.1:9090/api/v1/rules |
python3 -c "
import json,sys
d=json.load(sys.stdin)
groups=d.get(\"data\",{}).get(\"groups\",[])
rules=[r for g in groups for r in g.get(\"rules\",[]) if r.get(\"name\", \"\").startswith((\"WazuhCollector\", \"SecurityCore\"))]
print(\"RULE_COUNT:\",len(rules))
for r in rules:
    print(r.get(\"name\"), \"|\", r.get(\"health\"), \"|\", r.get(\"state\"))
"

echo "===== ACTIVE ALERTS ====="
curl -fsS http://127.0.0.1:9090/api/v1/alerts |
python3 -c "
import json,sys
d=json.load(sys.stdin)
alerts=d.get(\"data\",{}).get(\"alerts\",[])
selected=[a for a in alerts if a.get(\"labels\",{}).get(\"component\") in (\"wazuh-collector\", \"node-exporter\")]
print(\"ACTIVE_ALERT_COUNT:\",len(selected))
for a in selected:
    print(a.get(\"labels\",{}).get(\"alertname\"), \"|\", a.get(\"state\"), \"|\", a.get(\"labels\",{}).get(\"severity\"))
"
'
```

`RULE_COUNT: 9` で、9個とも `health` が `ok`・`state` が `inactive`（いまは異常なし）、`ACTIVE_ALERT_COUNT: 0` でした。

# おわりに

第33部で、Collector の状態を Prometheus で見張れるようにしました。

| 項目 | 結果 |
|---|---|
| 数値を書き出すスクリプト | `/usr/local/sbin/wazuh-collector-metrics.py`（root、`0755`） |
| 出力 | `/var/lib/prometheus/node-exporter/wazuh_collector.prom`（`0644`、6つの数値） |
| 定期実行 | `wazuh-collector-metrics.service`（oneshot）と `.timer`（15秒ごと） |
| 権限 | 状態ファイルの制限はそのまま。Node Exporter は読むだけ |
| Prometheus | LXC 103。job `security-core` で取り込み。設定のバックアップ `prometheus.yml.pre-wazuh-rules-20261122` |
| アラートのルール | `/etc/prometheus/rules/wazuh-collector-alerts.yml`（9個、すべて `ok`・`inactive`） |
| 通知 | Alertmanager は未設定（今回は設定しない） |

次の第34部では、Wazuh 本体（Manager・Indexer・Dashboard・API）の状態も、同じしくみで見張れるようにします。
