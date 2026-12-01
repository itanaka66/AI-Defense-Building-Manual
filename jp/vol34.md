---
title: "AI自律型サイバー防御システム 構築マニュアル 第2巻"
subtitle: "第34部　Wazuh本体の状態をPrometheusで監視する"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第34部です。第33部で Collector の状態を Prometheus で見張れるようにしました。ここでは同じしくみ（Node Exporter の Textfile Collector と、LXC 103 の Prometheus）で、**Wazuh 本体**を見張れるようにします。

| 見張るもの | 調べ方 |
|---|---|
| Wazuh Manager | 欠かせない9つのデーモンが動いているか |
| Wazuh Indexer | `https://127.0.0.1:9200/` が答えるか（401 も正常） |
| Wazuh Dashboard | `https://127.0.0.1:443/` が答えるか（302 も正常） |
| Wazuh API | `https://127.0.0.1:55000/` が答えるか（401 も正常） |

認証の情報はスクリプトに入れず、答えの HTTP のステータスだけを見ます。401（認証が要る）や 302（転送）も、サービスが答えている証拠として正常に数えます。

途中で、Manager の状態を `wazuh-control status` で調べる作りにしたところ、タイマーで動かすとロックの待ちで10秒を超えて失敗しました。Wazuh の PID ファイルを直接見る作りに直して解決します。

最後に、Wazuh 本体用のアラートのルールを7つ足し、Collector 用の9つとあわせて16のルールにします。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 220**：security-core（root）
  - **pve**：Proxmox のホスト（root）。LXC 103 の中のコマンドは `pct exec 103 -- bash -lc '…'` で実行します

# 第1章　いまの状態を調べる

ここまでの監視の構成は次のとおりです。

```text
Wazuh Manager
    │
    ▼
Wazuh Collector
    │
    ├── PostgreSQLへアラート保存
    │
    └── メトリクス生成（15秒間隔）
             │
             ▼
       Node Exporter
             │
             ▼
       Prometheus
             │
             ▼
       9個の監視ルール
```

## 1.1　サービスとディスク

> **実行先：VM 220**

```bash
echo "===== WAZUH RELATED SERVICES ====="
systemctl list-units --type=service --all --no-pager | grep -Ei 'wazuh|opensearch|indexer|filebeat|dashboard'

echo "===== INSTALLED WAZUH PACKAGES ====="
dpkg-query -W -f='${Package} ${Status} ${Version}\n' 2>/dev/null | grep -Ei 'wazuh|opensearch|filebeat'

echo "===== FILESYSTEM USAGE ====="
df -hT

echo "===== MEMORY ====="
free -h
```

Wazuh Manager・Indexer・Dashboard・Filebeat・Collector はどれも動いていました。ルートのファイルシステムの使用率は 12%、使えるメモリは約 12GiB です。

## 1.2　Manager の中のデーモンとポート

```bash
echo "===== WAZUH MANAGER INTERNAL STATUS ====="
/var/ossec/bin/wazuh-control status

echo "===== SERVICE DETAILS ====="
for s in wazuh-manager wazuh-indexer wazuh-dashboard filebeat; do
  echo "--- $s ---"
  systemctl show "$s" \
    -p ActiveState -p SubState -p MainPID -p ExecMainStatus
done

echo "===== LISTENING PORTS ====="
ss -lntp | grep -E ':(443|55000|5601|9200|9300|1514|1515|514|55000)\b'
```

`wazuh-analysisd`・`wazuh-remoted`（1514）・`wazuh-authd`（1515）などは動いていて、API（55000）・Indexer（9200・9300）・Dashboard（443）も待ち受けていました。`wazuh-clusterd`・`wazuh-maild`・`wazuh-agentlessd` などは止まっていますが、これらは使う機能によって動かないもので、異常ではありません。

## 1.3　HTTP の答え

```bash
echo "===== WAZUH INDEXER HTTP ====="
curl -k -sS -o /dev/null -w 'HTTP_STATUS=%{http_code}\n' \
  --connect-timeout 3 https://127.0.0.1:9200/

echo "===== WAZUH DASHBOARD HTTPS ====="
curl -k -sS -o /dev/null -w 'HTTP_STATUS=%{http_code}\n' \
  --connect-timeout 3 https://127.0.0.1:443/

echo "===== WAZUH API HTTP ====="
curl -sS -o /dev/null -w 'HTTP_STATUS=%{http_code}\n' \
  --connect-timeout 3 http://127.0.0.1:55000/
```

Indexer は 401、Dashboard は 302 でした。API は `http://` だったため答えがなく（`000`）、API は HTTPS で待ち受けているので、HTTPS で確かめ直します。

```bash
echo "===== WAZUH API HTTPS ====="
curl -k -sS -o /dev/null \
  -w 'HTTP_STATUS=%{http_code}\n' \
  --connect-timeout 3 https://127.0.0.1:55000/
```

`HTTP_STATUS=401` でした。3つとも答えています。

## 1.4　いまある監視の道具

```bash
echo "===== AVAILABLE MONITORING TOOLS ====="
for cmd in curl python3 systemctl ss; do
  command -v "$cmd"
done

echo "===== NODE EXPORTER SERVICE ====="
systemctl show prometheus-node-exporter \
  -p ActiveState -p SubState -p MainPID

echo "===== NODE EXPORTER TEXTFILE DIRECTORY ====="
ls -ld /var/lib/prometheus/node-exporter

echo "===== EXISTING TEXTFILE METRICS ====="
find /var/lib/prometheus/node-exporter \
  -maxdepth 1 -type f -name '*.prom' \
  -printf '%f\n' | sort
```

`.prom` は `apt.prom`・`nvme.prom`・`smartmon.prom`・`wazuh_collector.prom` の4つでした。

```bash
echo "===== EXISTING METRICS SCRIPT ====="
sed -n '1,240p' /usr/local/sbin/wazuh-collector-metrics.py

echo "===== NODE EXPORTER STARTUP ====="
systemctl show prometheus-node-exporter -p ExecStart

echo "===== NODE EXPORTER UNIT ====="
systemctl cat prometheus-node-exporter
```

新しいスクリプトも、第33部のスクリプトと同じく root で動かし、数値だけを一時ファイルに書いてから置き換える作りにします。

```bash
echo "===== NODE EXPORTER ARGUMENTS ====="
grep -vE '^[[:space:]]*(#|$)' /etc/default/prometheus-node-exporter

echo "===== TEXTFILE COLLECTOR CONFIGURATION ====="
grep -oE -- '--collector.textfile[^ ]*' \
  /etc/default/prometheus-node-exporter

echo "===== WAZUH MANAGER CONTROL STATUS EXIT ====="
/var/ossec/bin/wazuh-control status >/dev/null 2>&1
echo "WAZUH_CONTROL_EXIT=$?"
```

`wazuh-control status` の終了コードは `1` でした。止まっている任意のデーモンも含めて判定するためで、Manager 全体の異常ではありません。監視では、欠かせないデーモンだけを1つずつ見ます。

```bash
echo "===== NODE EXPORTER PROCESS ARGUMENTS ====="
ps -ww -p 806 -o pid=,user=,args=

echo "===== TEXTFILE COLLECTOR METRICS ====="
curl -fsS http://192.168.0.220:9100/metrics \
  | grep -E '^node_scrape_collector_success\{collector="textfile"\}|^node_textfile_mtime_seconds'

echo "===== NODE EXPORTER VERSION ====="
/usr/bin/prometheus-node-exporter --version
```

`node_scrape_collector_success{collector="textfile"}` は 1 で、4つのファイルとも読まれていました。Node Exporter の起動の引数を変える必要はありません。ディスクやメモリは Node Exporter の標準の数値をそのまま使います。

# 第2章　Wazuh 本体の数値を書き出すスクリプト

構築時は、作る前に承認を取りました。

## 2.1　スクリプトを作る

> **実行先：VM 220**

```bash
cat > /usr/local/sbin/wazuh-platform-metrics.py <<'PY'
#!/usr/bin/python3
import os
import re
import subprocess
import tempfile
from pathlib import Path

OUTPUT_DIR = Path("/var/lib/prometheus/node-exporter")
OUTPUT = OUTPUT_DIR / "wazuh_platform.prom"

REQUIRED_DAEMONS = [
    "wazuh-analysisd",
    "wazuh-remoted",
    "wazuh-syscheckd",
    "wazuh-logcollector",
    "wazuh-modulesd",
    "wazuh-db",
    "wazuh-execd",
    "wazuh-monitord",
    "wazuh-authd",
]

ENDPOINTS = {
    "indexer": {
        "url": "https://127.0.0.1:9200/",
        "expected": {200, 401, 403},
    },
    "dashboard": {
        "url": "https://127.0.0.1:443/",
        "expected": {200, 301, 302, 303, 307, 308},
    },
    "api": {
        "url": "https://127.0.0.1:55000/",
        "expected": {200, 401, 403},
    },
}

def manager_status():
    result = subprocess.run(
        ["/var/ossec/bin/wazuh-control", "status"],
        capture_output=True,
        text=True,
        timeout=10,
        check=False,
    )

    statuses = {}
    for line in result.stdout.splitlines():
        match = re.fullmatch(
            r"(wazuh-[A-Za-z0-9_-]+) is (running|not running)\.\.\.",
            line.strip(),
        )
        if match:
            statuses[match.group(1)] = int(match.group(2) == "running")

    daemon_values = {
        daemon: statuses.get(daemon, 0)
        for daemon in REQUIRED_DAEMONS
    }
    manager_up = int(all(daemon_values.values()))
    return manager_up, daemon_values

def endpoint_status(name, config):
    result = subprocess.run(
        [
            "/usr/bin/curl",
            "--silent",
            "--show-error",
            "--output", "/dev/null",
            "--write-out", "%{http_code}",
            "--insecure",
            "--connect-timeout", "3",
            "--max-time", "5",
            config["url"],
        ],
        capture_output=True,
        text=True,
        timeout=7,
        check=False,
    )

    raw = result.stdout.strip()
    try:
        code = int(raw)
    except (ValueError, TypeError):
        code = 0

    up = int(result.returncode == 0 and code in config["expected"])
    return up, code

def build_metrics():
    manager_up, daemon_values = manager_status()

    lines = [
        "# HELP wazuh_manager_up All required Wazuh Manager daemons are running.",
        "# TYPE wazuh_manager_up gauge",
        f"wazuh_manager_up {manager_up}",
        "# HELP wazuh_manager_daemon_up Required Wazuh Manager daemon state.",
        "# TYPE wazuh_manager_daemon_up gauge",
    ]

    for daemon, value in daemon_values.items():
        lines.append(
            f'wazuh_manager_daemon_up{{daemon="{daemon}"}} {value}'
        )

    for name, config in ENDPOINTS.items():
        up, code = endpoint_status(name, config)
        lines.extend([
            f"# HELP wazuh_{name}_up Endpoint returned an expected HTTP status.",
            f"# TYPE wazuh_{name}_up gauge",
            f"wazuh_{name}_up {up}",
            f"# HELP wazuh_{name}_http_status HTTP status code; zero means no response.",
            f"# TYPE wazuh_{name}_http_status gauge",
            f"wazuh_{name}_http_status {code}",
        ])

    return "\n".join(lines) + "\n"

def main():
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    content = build_metrics()
    fd, temporary = tempfile.mkstemp(
        prefix=".wazuh_platform.", suffix=".tmp", dir=OUTPUT_DIR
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

chmod 0755 /usr/local/sbin/wazuh-platform-metrics.py

echo "===== PYTHON SYNTAX CHECK ====="
python3 -m py_compile /usr/local/sbin/wazuh-platform-metrics.py
echo "SYNTAX_EXIT=$?"

echo "===== SCRIPT PERMISSIONS ====="
stat -c '%A %U:%G %n' /usr/local/sbin/wazuh-platform-metrics.py
```

`SYNTAX_EXIT=0`、`-rwxr-xr-x root:root` でした。長い内容を貼り付けると端末の表示が崩れることがあるため、ファイルの中身を行番号つきで確かめます。

```bash
nl -ba /usr/local/sbin/wazuh-platform-metrics.py
```

150行で、意図どおりの内容でした。

## 2.2　一度だけ動かす

```bash
echo "===== RUN PLATFORM METRICS ====="
/usr/bin/python3 /usr/local/sbin/wazuh-platform-metrics.py
echo "SCRIPT_EXIT=$?"

echo "===== GENERATED METRICS ====="
cat /var/lib/prometheus/node-exporter/wazuh_platform.prom

echo "===== FILE PERMISSIONS ====="
stat -c '%A %U:%G %s bytes %n' \
  /var/lib/prometheus/node-exporter/wazuh_platform.prom
```

`wazuh_manager_up 1`、9つのデーモンがすべて 1、`wazuh_indexer_up 1`（401）、`wazuh_dashboard_up 1`（302）、`wazuh_api_up 1`（401）でした。ファイルは `-rw-r--r-- root:root`、1,446 バイトです。

## 2.3　サービスとタイマー

```bash
cat > /etc/systemd/system/wazuh-platform-metrics.service <<'UNIT'
[Unit]
Description=Export Wazuh Platform health metrics for Node Exporter

[Service]
Type=oneshot
User=root
Group=root
UMask=0022
ExecStart=/usr/bin/python3 /usr/local/sbin/wazuh-platform-metrics.py
TimeoutStartSec=30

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
RestrictAddressFamilies=AF_UNIX AF_INET AF_INET6

ReadOnlyPaths=/var/ossec
ReadWritePaths=/var/lib/prometheus/node-exporter
UNIT

cat > /etc/systemd/system/wazuh-platform-metrics.timer <<'UNIT'
[Unit]
Description=Periodic Wazuh Platform metrics update

[Timer]
OnBootSec=45s
OnUnitActiveSec=15s
AccuracySec=1s
Unit=wazuh-platform-metrics.service

[Install]
WantedBy=timers.target
UNIT

echo "===== SYSTEMD UNIT VALIDATION ====="
systemd-analyze verify \
  /etc/systemd/system/wazuh-platform-metrics.service \
  /etc/systemd/system/wazuh-platform-metrics.timer
echo "VERIFY_EXIT=$?"

echo "===== CREATED FILES ====="
stat -c '%A %U:%G %n' \
  /etc/systemd/system/wazuh-platform-metrics.service \
  /etc/systemd/system/wazuh-platform-metrics.timer
```

`VERIFY_EXIT=0` でした。こちらも貼り付けの表示が崩れたため、中身を確かめます。

```bash
echo "===== SERVICE UNIT ====="
cat /etc/systemd/system/wazuh-platform-metrics.service

echo "===== TIMER UNIT ====="
cat /etc/systemd/system/wazuh-platform-metrics.timer

echo "===== TIMER UNIT VALIDATION ====="
systemd-analyze verify /etc/systemd/system/wazuh-platform-metrics.timer
echo "TIMER_VERIFY_EXIT=$?"
```

2つとも正しく書かれ、`TIMER_VERIFY_EXIT=0` でした。タイマーを有効にします。

```bash
systemctl daemon-reload
systemctl enable --now wazuh-platform-metrics.timer

echo "===== TIMER STATE ====="
systemctl is-active wazuh-platform-metrics.timer
systemctl is-enabled wazuh-platform-metrics.timer

echo "===== TIMER SCHEDULE ====="
systemctl list-timers wazuh-platform-metrics.timer --no-pager
```

`active`・`enabled` になりました。

# 第3章　タイマーで動かすと失敗した

## 3.1　失敗を見つける

```bash
echo "===== TIMER DETAILS ====="
systemctl show wazuh-platform-metrics.timer \
  -p ActiveState -p SubState -p LastTriggerUSec \
  -p NextElapseUSecRealtime -p Result

echo "===== SERVICE RESULT ====="
systemctl show wazuh-platform-metrics.service \
  -p ActiveState -p SubState -p Result -p ExecMainStatus

echo "===== RECENT SERVICE LOG ====="
journalctl -u wazuh-platform-metrics.service -n 15 --no-pager

echo "===== METRICS FILE UPDATE ====="
stat -c '%y %s bytes %n' \
  /var/lib/prometheus/node-exporter/wazuh_platform.prom
```

サービスは失敗していて、ログには次のエラーがありました。`.prom` ファイルも書き換わっていません。

```text
subprocess.TimeoutExpired:
wazuh-control status timed out after 10 seconds
```

```bash
echo "===== PLATFORM METRICS PROCESSES ====="
ps -eo pid,ppid,stat,etime,args | grep -E '[w]azuh-platform-metrics|[w]azuh-control|[w]azuh-control status'

echo "===== WAZUH MANAGER SERVICE ====="
systemctl show wazuh-manager.service \
  -p ActiveState -p SubState -p MainPID -p Result

echo "===== MANAGER PROCESS SUMMARY ====="
ps -eo stat,comm | grep -E 'wazuh|PID' | head -40
```

Wazuh Manager は `active` / `running` で、9つのデーモンも動いていました。止まっているのは `/bin/sh /var/ossec/bin/wazuh-control status` で、答えを待ったままになっていました。

## 3.2　監視のサービスだけを止める

調べているあいだ、監視のタイマーとサービスだけを止めます。Wazuh Manager や Collector は止めません。

```bash
systemctl stop wazuh-platform-metrics.timer

echo "===== TIMER STATE ====="
systemctl is-active wazuh-platform-metrics.timer

echo "===== METRICS SERVICE STATE ====="
systemctl show wazuh-platform-metrics.service \
  -p ActiveState -p SubState -p Result -p ExecMainStatus

echo "===== REMAINING PROCESSES ====="
ps -eo pid,ppid,stat,etime,args | grep -E '[w]azuh-platform-metrics|[w]azuh-control'
```

タイマーは止まりましたが、すでに動いていたサービス（`activating`）と `wazuh-control status` が残っていました。

```bash
systemctl stop wazuh-platform-metrics.service

echo "===== METRICS SERVICE ====="
systemctl show wazuh-platform-metrics.service \
  -p ActiveState -p SubState -p Result -p ExecMainStatus

echo "===== REMAINING PROCESSES ====="
ps -eo pid,ppid,stat,etime,args | grep -E '[w]azuh-platform-metrics|[w]azuh-control'
```

サービスは `failed` になり、残っているプロセスはなくなりました。

## 3.3　原因を調べる

```bash
echo "===== STATUS IMPLEMENTATION ====="
grep -n -A100 -B20 'status)' /var/ossec/bin/wazuh-control | head -140

echo "===== STATUS RELATED FUNCTIONS ====="
grep -n -E 'status|is_running|pid|timeout|sleep' \
  /var/ossec/bin/wazuh-control | head -100

echo "===== MANAGER PROCESS DETAILS ====="
ps -eo pid,ppid,stat,wchan:24,etime,comm | grep -E 'wazuh|PID'
```

`status` は、最初にロックを取ってから全デーモンを調べる作りでした。

```bash
echo "===== LOCK IMPLEMENTATION ====="
sed -n '35,110p' /var/ossec/bin/wazuh-control

echo "===== STATUS FUNCTION ====="
sed -n '180,235p' /var/ossec/bin/wazuh-control

echo "===== LOCK FILE STATE ====="
ls -la /var/ossec/var/run/wazuh-control* \
  /var/ossec/var/run/*.lock 2>/dev/null
```

ロックを取るのに**最大60秒待つ**作りで、スクリプトの10秒の制限を超えていました。監視から `wazuh-control` を呼ぶ必要はありません。Wazuh 自身がデーモンの状態を調べる方法（PID ファイル）を確かめます。

```bash
echo "===== WAZUH PID FILES ====="
find /var/ossec/var/run -maxdepth 1 -type f \
  -name 'wazuh-*.pid' -printf '%f\n' | sort

echo "===== PSTATUS IMPLEMENTATION ====="
sed -n '460,498p' /var/ossec/bin/wazuh-control

echo "===== START SCRIPT LOCK DIRECTORY ====="
ls -ld /var/ossec/var/start-script-lock 2>&1
```

9つのデーモンすべてに `wazuh-<名前>-<PID>.pid` のファイルがあり、PID はプロセスの一覧と同じでした。`pstatus()` は、PID ファイルを読んで `kill -0` で生きているかを見るだけの処理です。

# 第4章　PID ファイルを見る作りに直す

## 4.1　関数を置き換える

`manager_status()` だけを、PID ファイルと `os.kill(pid, 0)` で調べる作りに置き換えます。HTTP を見る処理と書き出しの処理はそのままです。

先に、次のコマンドでスクリプトのバックアップを取ります。

`cp -a /usr/local/sbin/wazuh-platform-metrics.py /usr/local/sbin/wazuh-platform-metrics.py.pre-pid-check-20261122`

置き換えは、正規表現を使わず、関数の始まりと次の関数の始まりの位置で行います。

> **実行先：VM 220**

```bash
python3 - <<'PY'
from pathlib import Path

path = Path("/usr/local/sbin/wazuh-platform-metrics.py")
source = path.read_text()

start = source.index("def manager_status():")
end = source.index("def endpoint_status(", start)

replacement = '''def manager_status():
    statuses = {}

    for daemon in REQUIRED_DAEMONS:
        running = False
        pid_files = sorted(
            Path("/var/ossec/var/run").glob(f"{daemon}-*.pid")
        )

        for pid_file in pid_files:
            try:
                pid = int(pid_file.read_text().strip())
                if pid > 1:
                    os.kill(pid, 0)
                    running = True
                    break
            except (ValueError, OSError):
                continue

        statuses[daemon] = int(running)

    manager_up = int(all(statuses.values()))
    return manager_up, statuses

'''

path.write_text(source[:start] + replacement + source[end:])
print("REPLACEMENT=SUCCESS")
PY

echo "===== SYNTAX CHECK ====="
python3 -m py_compile /usr/local/sbin/wazuh-platform-metrics.py
echo "SYNTAX_EXIT=$?"

echo "===== UPDATED FUNCTION ====="
sed -n '35,75p' /usr/local/sbin/wazuh-platform-metrics.py
```

`REPLACEMENT=SUCCESS`、`SYNTAX_EXIT=0` でした。

## 4.2　直したスクリプトを試す

タイマーは止めたままにします。

```bash
echo "===== RUN UPDATED METRICS SCRIPT ====="
/usr/bin/python3 /usr/local/sbin/wazuh-platform-metrics.py
echo "SCRIPT_EXIT=$?"

echo "===== MANAGER METRICS ====="
grep -E '^wazuh_manager_' \
  /var/lib/prometheus/node-exporter/wazuh_platform.prom

echo "===== ENDPOINT METRICS ====="
grep -E '^wazuh_(indexer|dashboard|api)_' \
  /var/lib/prometheus/node-exporter/wazuh_platform.prom

echo "===== FILE UPDATE ====="
stat -c '%y %s bytes %n' \
  /var/lib/prometheus/node-exporter/wazuh_platform.prom
```

`SCRIPT_EXIT=0` で、`wazuh_manager_up 1`、9つのデーモンがすべて 1、3つの HTTP もすべて `up 1` でした。

systemd の制限のもとでも動くかを試します。

```bash
systemctl reset-failed wazuh-platform-metrics.service

echo "===== RUN SYSTEMD SERVICE ====="
systemctl start wazuh-platform-metrics.service
echo "START_EXIT=$?"

echo "===== SERVICE RESULT ====="
systemctl show wazuh-platform-metrics.service \
  -p ActiveState -p SubState -p Result -p ExecMainStatus

echo "===== SERVICE LOG ====="
journalctl -u wazuh-platform-metrics.service -n 15 --no-pager

echo "===== METRICS FILE ====="
stat -c '%y %s bytes %n' \
  /var/lib/prometheus/node-exporter/wazuh_platform.prom
```

`START_EXIT=0`、`Result=success`、`ExecMainStatus=0` でした（oneshot なので、終わると `inactive` / `dead` になるのが正常です）。

## 4.3　タイマーを戻す

```bash
systemctl enable --now wazuh-platform-metrics.timer

echo "===== TIMER STATE ====="
systemctl is-active wazuh-platform-metrics.timer
systemctl is-enabled wazuh-platform-metrics.timer

echo "===== TIMER SCHEDULE ====="
systemctl list-timers --all wazuh-platform-metrics.timer --no-pager
```

少し時間をおいて、続けて動いているかを確かめます。

```bash
echo "===== TIMER DETAILS ====="
systemctl show wazuh-platform-metrics.timer \
  -p ActiveState -p SubState -p LastTriggerUSec \
  -p NextElapseUSecRealtime -p Result

echo "===== SERVICE RESULT ====="
systemctl show wazuh-platform-metrics.service \
  -p ActiveState -p SubState -p Result -p ExecMainStatus

echo "===== RECENT LOG ====="
journalctl -u wazuh-platform-metrics.service -n 12 --no-pager

echo "===== METRICS FILE ====="
stat -c '%y %s bytes %n' \
  /var/lib/prometheus/node-exporter/wazuh_platform.prom
```

タイマーは `active` / `waiting`、サービスは `success` で、`.prom` ファイルも15秒ごとに書き換わっていました。

## 4.4　Node Exporter から見えるか

> **注意**：Node Exporter は `127.0.0.1` ではなく `192.168.0.220:9100` で待ち受けています。`http://127.0.0.1:9100/metrics` ではつながりません。

```bash
echo "===== NODE EXPORTER PLATFORM METRICS ====="
curl -fsS http://192.168.0.220:9100/metrics \
  | grep -E '^wazuh_(manager|indexer|dashboard|api)_'
```

`wazuh_manager_up`・9つの `wazuh_manager_daemon_up`・`wazuh_indexer_up`・`wazuh_dashboard_up`・`wazuh_api_up` などが表示されました。

# 第5章　Prometheus に取り込む

## 5.1　取り込まれたか

> **実行先：pve**（`root@pve:~#` で実行します。VM 220 では `pct` は使えません）

```bash
pct exec 103 -- bash -lc '
echo "===== PROMETHEUS TARGET ====="
curl -fsS "http://127.0.0.1:9090/api/v1/query?query=up%7Bjob%3D%22security-core%22%7D"

echo
echo "===== WAZUH MANAGER ====="
curl -fsS "http://127.0.0.1:9090/api/v1/query?query=wazuh_manager_up"

echo
echo "===== WAZUH INDEXER ====="
curl -fsS "http://127.0.0.1:9090/api/v1/query?query=wazuh_indexer_up"

echo
echo "===== WAZUH DASHBOARD ====="
curl -fsS "http://127.0.0.1:9090/api/v1/query?query=wazuh_dashboard_up"

echo
echo "===== WAZUH API ====="
curl -fsS "http://127.0.0.1:9090/api/v1/query?query=wazuh_api_up"
echo
'
```

すべて `status=success` で値は `1`、`job="security-core"`・`instance="192.168.0.220:9100"` で取り込まれていました。Prometheus の設定は変えていません。

```bash
pct exec 103 -- bash -lc '
echo "===== WAZUH MANAGER DAEMON METRICS ====="
curl -fsS -G "http://127.0.0.1:9090/api/v1/query" \
  --data-urlencode "query=wazuh_manager_daemon_up"

echo
echo "===== DAEMON METRIC COUNT ====="
curl -fsS -G "http://127.0.0.1:9090/api/v1/query" \
  --data-urlencode "query=count(wazuh_manager_daemon_up)"
echo
'
```

`wazuh_manager_daemon_up` は9本あり、すべて 1、`count(wazuh_manager_daemon_up)` は `9` でした。

# 第6章　Wazuh 本体用のアラートのルール

構築時は、ルールを足す前に承認を取りました。

## 6.1　いまのルール

```bash
pct exec 103 -- bash -lc '
echo "===== EXISTING WAZUH COLLECTOR RULES ====="
cat /etc/prometheus/rules/wazuh-collector-alerts.yml

echo
echo "===== REGISTERED RULE FILES ====="
grep -n -A5 -B2 "rule_files:" /etc/prometheus/prometheus.yml
'
```

Collector 用のルール（第33部）の名前の付け方とラベルに合わせ、別のファイル `/etc/prometheus/rules/wazuh-platform-alerts.yml` に足します。`rule_files` は `/etc/prometheus/rules/*.yml` なので、Prometheus の設定は変えなくても読み込まれます。

## 6.2　ルールのファイル

| ルール | 条件 | 重要度 |
|---|---|---|
| `WazuhManagerDown` | Manager が止まった状態が1分 | critical |
| `WazuhManagerDaemonDown` | 欠かせないデーモンが止まった状態が1分 | critical |
| `WazuhIndexerDown` | Indexer が答えない状態が1分 | critical |
| `WazuhDashboardDown` | Dashboard が答えない状態が1分 | warning |
| `WazuhAPIDown` | API が答えない状態が1分 | critical |
| `WazuhPlatformMetricsMissing` | 数値が届かない状態が1分 | critical |
| `WazuhPlatformMetricsStale` | `.prom` が60秒以上書き換わらない | critical |

同じ名前のファイルがあれば、上書きせずに止まります。

```bash
pct exec 103 -- bash -lc '
FILE=/etc/prometheus/rules/wazuh-platform-alerts.yml

if [ -e "$FILE" ]; then
    echo "ERROR: File already exists; refusing to overwrite."
    stat "$FILE"
else
    cat > "$FILE" <<'"'"'YAML'"'"'
groups:
  - name: wazuh-platform
    interval: 15s
    rules:
      - alert: WazuhManagerDown
        expr: wazuh_manager_up{job="security-core"} == 0
        for: 1m
        labels:
          severity: critical
          component: wazuh-manager
        annotations:
          summary: "Wazuh Manager is not running"
          description: "Wazuh Manager has been unavailable for at least 1 minute."

      - alert: WazuhManagerDaemonDown
        expr: wazuh_manager_daemon_up{job="security-core"} == 0
        for: 1m
        labels:
          severity: critical
          component: wazuh-manager
        annotations:
          summary: "A required Wazuh Manager daemon is down"
          description: "A required Wazuh Manager daemon has been down for at least 1 minute. Check the daemon label."

      - alert: WazuhIndexerDown
        expr: wazuh_indexer_up{job="security-core"} == 0
        for: 1m
        labels:
          severity: critical
          component: wazuh-indexer
        annotations:
          summary: "Wazuh Indexer is unreachable"
          description: "Wazuh Indexer health endpoint has failed for at least 1 minute."

      - alert: WazuhDashboardDown
        expr: wazuh_dashboard_up{job="security-core"} == 0
        for: 1m
        labels:
          severity: warning
          component: wazuh-dashboard
        annotations:
          summary: "Wazuh Dashboard is unreachable"
          description: "Wazuh Dashboard endpoint has failed for at least 1 minute."

      - alert: WazuhAPIDown
        expr: wazuh_api_up{job="security-core"} == 0
        for: 1m
        labels:
          severity: critical
          component: wazuh-api
        annotations:
          summary: "Wazuh API is unreachable"
          description: "Wazuh API endpoint has failed for at least 1 minute."

      - alert: WazuhPlatformMetricsMissing
        expr: absent(wazuh_manager_up{job="security-core"}) or absent(wazuh_indexer_up{job="security-core"}) or absent(wazuh_dashboard_up{job="security-core"}) or absent(wazuh_api_up{job="security-core"})
        for: 1m
        labels:
          severity: critical
          component: wazuh-platform
        annotations:
          summary: "Wazuh Platform metrics are missing"
          description: "One or more Wazuh Platform health metrics have been absent from Prometheus for at least 1 minute."

      - alert: WazuhPlatformMetricsStale
        expr: time() - node_textfile_mtime_seconds{job="security-core",file="/var/lib/prometheus/node-exporter/wazuh_platform.prom"} > 60
        for: 0m
        labels:
          severity: critical
          component: wazuh-platform
        annotations:
          summary: "Wazuh Platform metrics file is stale"
          description: "The Wazuh Platform metrics textfile has not been updated for more than 60 seconds."
YAML
    echo "FILE_CREATED=$?"
    chmod 0644 "$FILE"
    echo "===== FILE DETAILS ====="
    stat -c "%A %U:%G %s bytes %n" "$FILE"
fi
'
```

`-rw-r--r-- root:root 2823 bytes` で作られました。

## 6.3　検査して読み込ませる

```bash
pct exec 103 -- bash -lc '
echo "===== PLATFORM RULE VALIDATION ====="
promtool check rules /etc/prometheus/rules/wazuh-platform-alerts.yml
echo "PLATFORM_RULE_EXIT=$?"

echo
echo "===== FULL PROMETHEUS CONFIG VALIDATION ====="
promtool check config /etc/prometheus/prometheus.yml
echo "CONFIG_EXIT=$?"
'
```

Wazuh 本体のルールは `SUCCESS: 7 rules found`、設定全体の検査でも Collector のルール（9）と2つのファイルが読めて、終了コードはすべて 0 でした。

```bash
pct exec 103 -- bash -lc '
echo "===== PROMETHEUS RELOAD ====="
systemctl reload prometheus
echo "RELOAD_EXIT=$?"

echo
echo "===== SERVICE STATUS ====="
systemctl is-active prometheus

echo
echo "===== MAIN PID ====="
systemctl show prometheus -p MainPID

echo
echo "===== RECENT LOG ====="
journalctl -u prometheus -n 15 --no-pager
'
```

`RELOAD_EXIT=0`、Prometheus は `active` で、PID は `98` のまま変わらず、`Completed loading of configuration file` が出ました。

## 6.4　16のルールを確かめる

```bash
pct exec 103 -- bash -lc '
echo "===== WAZUH ALERT RULES ====="
curl -fsS "http://127.0.0.1:9090/api/v1/rules" \
  | python3 -c "
import json,sys
data=json.load(sys.stdin)
groups=data.get(\"data\",{}).get(\"groups\",[])
for group in groups:
    if group.get(\"name\", \"\").startswith(\"wazuh-\"):
        rules=group.get(\"rules\",[])
        print(\"GROUP:\", group[\"name\"])
        for rule in rules:
            print(
                rule.get(\"name\"),
                \"health=\" + str(rule.get(\"health\")),
                \"state=\" + str(rule.get(\"state\"))
            )
        print(\"COUNT:\", len(rules))
"

echo
echo "===== ACTIVE ALERT COUNT ====="
curl -fsS "http://127.0.0.1:9090/api/v1/alerts" \
  | python3 -c "
import json,sys
data=json.load(sys.stdin)
alerts=data.get(\"data\",{}).get(\"alerts\",[])
print(\"ACTIVE_ALERT_COUNT:\",len(alerts))
"
'
```

| グループ | ルールの数 | 状態 |
|---|---:|---|
| `wazuh-collector` | 9 | すべて `health=ok`・`state=inactive` |
| `wazuh-platform` | 7 | すべて `health=ok`・`state=inactive` |

`ACTIVE_ALERT_COUNT: 0` でした。`inactive` は、いまはどのルールの条件にも当たっていないということです。

# おわりに

第34部で、Wazuh 本体の状態も Prometheus で見張れるようにしました。

| 項目 | 結果 |
|---|---|
| スクリプト | `/usr/local/sbin/wazuh-platform-metrics.py`（root、`0755`）。バックアップ `wazuh-platform-metrics.py.pre-pid-check-20261122` |
| Manager の調べ方 | `wazuh-control status` ではなく、PID ファイルと `kill -0`（Wazuh のロックに触れない） |
| 出力 | `/var/lib/prometheus/node-exporter/wazuh_platform.prom` |
| 定期実行 | `wazuh-platform-metrics.service`（oneshot）と `.timer`（15秒ごと） |
| Prometheus | 設定は変えずに取り込み。ルールのファイル `/etc/prometheus/rules/wazuh-platform-alerts.yml`（7つ） |
| ルールの合計 | Collector 9 ＋ Wazuh 本体 7 ＝ 16、すべて `ok`・`inactive`、発報 0 |
| 通知 | Alertmanager は未設定 |

次の第35部では、本番のサービスを止めずに、試験用のデータでルールが正しく発報するかを試し、本番の値も確かめます。
