---
title: "AI自律型サイバー防御システム 構築マニュアル 第2巻"
subtitle: "第35部　アラートのルールの試験と本番での確認"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第35部です。第33部・第34部で、Collector 用の9つと Wazuh 本体用の7つ、あわせて16のアラートのルールを Prometheus に入れました。ただし、いまは異常がないので、ルールが本当に発報するかはまだわかりません。

ここでは、**本番のサービスを止めずに**ルールを試します。Prometheus の `promtool test rules` は、試験用の時系列のデータをファイルに書いておき、そのデータでルールを評価して、決めておいた結果と比べる道具です。

1. Wazuh 本体用の7つのルールについて、正常のときに発報しないこと、異常のときに発報することを試す
2. 本番の Prometheus で、実際の値と16のルールの状態を確かめる

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **pve**：Proxmox のホスト（root）。LXC 103（`lxc-prometheus`）の中のコマンドは `pct exec 103 -- …` で実行します

# 第1章　ルールの試験の準備

## 1.1　promtool の機能

> **実行先：pve**

```bash
pct exec 103 -- bash -lc '
echo "===== PROMETHEUS VERSION ====="
promtool --version

echo
echo "===== RULE TEST HELP ====="
promtool test rules --help
'
```

promtool は 3.12.0 で、`test rules` が使えます。

## 1.2　試験のファイル

7つのルールを、次の4つの場面で試します。

| 場面 | 入れるデータ | 決めておく結果 |
|---|---|---|
| `normal-no-alerts` | すべて 1、`.prom` も新しい | 7つとも発報しない |
| `service-down-alerts` | Manager・デーモン・Indexer・Dashboard・API がすべて 0 | 5つのルールが発報する |
| `metrics-missing-alert` | API の数値だけがない | `WazuhPlatformMetricsMissing` が発報する |
| `metrics-stale-alert` | `.prom` の更新時刻が古い | `WazuhPlatformMetricsStale` が発報する |

試験のファイルは `/tmp` に置き、本番のルールのファイルは変えません。

```bash
pct exec 103 -- bash -lc '
cat > /tmp/wazuh-platform-alerts.test.yml <<'"'"'YAML'"'"'
rule_files:
  - /etc/prometheus/rules/wazuh-platform-alerts.yml

evaluation_interval: 15s

tests:
  - name: normal-no-alerts
    interval: 15s
    input_series:
      - series: wazuh_manager_up{job="security-core"}
        values: "1+0x8"
      - series: wazuh_manager_daemon_up{job="security-core",daemon="wazuh-analysisd"}
        values: "1+0x8"
      - series: wazuh_indexer_up{job="security-core"}
        values: "1+0x8"
      - series: wazuh_dashboard_up{job="security-core"}
        values: "1+0x8"
      - series: wazuh_api_up{job="security-core"}
        values: "1+0x8"
      - series: node_textfile_mtime_seconds{job="security-core",file="/var/lib/prometheus/node-exporter/wazuh_platform.prom"}
        values: "120+0x8"
    alert_rule_test:
      - eval_time: 2m
        alertname: WazuhManagerDown
        exp_alerts: []
      - eval_time: 2m
        alertname: WazuhManagerDaemonDown
        exp_alerts: []
      - eval_time: 2m
        alertname: WazuhIndexerDown
        exp_alerts: []
      - eval_time: 2m
        alertname: WazuhDashboardDown
        exp_alerts: []
      - eval_time: 2m
        alertname: WazuhAPIDown
        exp_alerts: []
      - eval_time: 2m
        alertname: WazuhPlatformMetricsMissing
        exp_alerts: []
      - eval_time: 2m
        alertname: WazuhPlatformMetricsStale
        exp_alerts: []

  - name: service-down-alerts
    interval: 15s
    input_series:
      - series: wazuh_manager_up{job="security-core"}
        values: "0+0x8"
      - series: wazuh_manager_daemon_up{job="security-core",daemon="wazuh-analysisd"}
        values: "0+0x8"
      - series: wazuh_indexer_up{job="security-core"}
        values: "0+0x8"
      - series: wazuh_dashboard_up{job="security-core"}
        values: "0+0x8"
      - series: wazuh_api_up{job="security-core"}
        values: "0+0x8"
    alert_rule_test:
      - eval_time: 1m
        alertname: WazuhManagerDown
        exp_alerts:
          - exp_labels:
              job: security-core
              severity: critical
              component: wazuh-manager
      - eval_time: 1m
        alertname: WazuhManagerDaemonDown
        exp_alerts:
          - exp_labels:
              job: security-core
              daemon: wazuh-analysisd
              severity: critical
              component: wazuh-manager
      - eval_time: 1m
        alertname: WazuhIndexerDown
        exp_alerts:
          - exp_labels:
              job: security-core
              severity: critical
              component: wazuh-indexer
      - eval_time: 1m
        alertname: WazuhDashboardDown
        exp_alerts:
          - exp_labels:
              job: security-core
              severity: warning
              component: wazuh-dashboard
      - eval_time: 1m
        alertname: WazuhAPIDown
        exp_alerts:
          - exp_labels:
              job: security-core
              severity: critical
              component: wazuh-api

  - name: metrics-missing-alert
    interval: 15s
    input_series:
      - series: wazuh_manager_up{job="security-core"}
        values: "1+0x8"
      - series: wazuh_indexer_up{job="security-core"}
        values: "1+0x8"
      - series: wazuh_dashboard_up{job="security-core"}
        values: "1+0x8"
    alert_rule_test:
      - eval_time: 1m
        alertname: WazuhPlatformMetricsMissing
        exp_alerts:
          - exp_labels:
              job: security-core
              severity: critical
              component: wazuh-platform

  - name: metrics-stale-alert
    interval: 15s
    input_series:
      - series: node_textfile_mtime_seconds{job="security-core",file="/var/lib/prometheus/node-exporter/wazuh_platform.prom"}
        values: "0+0x8"
    alert_rule_test:
      - eval_time: 2m
        alertname: WazuhPlatformMetricsStale
        exp_alerts:
          - exp_labels:
              job: security-core
              file: /var/lib/prometheus/node-exporter/wazuh_platform.prom
              severity: critical
              component: wazuh-platform
YAML

echo "===== TEST FILE SYNTAX CHECK ====="
python3 -c "import yaml; yaml.safe_load(open(\"/tmp/wazuh-platform-alerts.test.yml\")); print(\"YAML_SYNTAX=OK\")"
echo "===== TEST FILE DETAILS ====="
stat -c "%A %U:%G %s bytes %n" /tmp/wazuh-platform-alerts.test.yml
'
```

ファイルは `-rw-r--r-- root:root 4001 bytes` で作られました。最後の Python での YAML の確かめは、LXC 103 に `python3-yaml` が入っていないため `ModuleNotFoundError: No module named 'yaml'` になりますが、問題ありません。YAML の読み込みは、次の `promtool test rules` が行います（パッケージは足しません）。

# 第2章　ルールを試す

## 2.1　1回目

```bash
pct exec 103 -- bash -lc '
echo "===== PROMETHEUS RULE UNIT TEST ====="
promtool test rules /tmp/wazuh-platform-alerts.test.yml
echo "PROMTOOL_TEST_EXIT=$?"
'
```

`FAILED`（`PROMTOOL_TEST_EXIT=1`）でした。中身を見ると、**7つの異常のルールはどれも期待どおりに発報していて**、正常の場面の「発報しない」も合っていました。合わなかったのは、試験のファイルで `exp_annotations`（`summary`・`description`）を書いていなかったためです。promtool は、実際のアラートに付く注釈まで比べます。

## 2.2　期待する注釈を足す

まず、試験のファイルの該当の部分を読みます。

```bash
pct exec 103 -- bash -lc '
echo "===== TEST FILE: ALERT EXPECTATIONS ====="
grep -n -A12 -B2 "alertname:\|exp_alerts:" /tmp/wazuh-platform-alerts.test.yml
'
```

異常の場面の期待値は `exp_labels` の下にあります。それと同じ高さに `exp_annotations` を足します。正常の場面の `exp_alerts: []` はそのままです。注釈の文は、本番のルール（第34部）と同じものにします。

```bash
pct exec 103 -- bash -lc '
python3 - <<'"'"'PY'"'"'
from pathlib import Path

p = Path("/tmp/wazuh-platform-alerts.test.yml")
lines = p.read_text().splitlines()

annotations = {
    "WazuhManagerDown": (
        "Wazuh Manager is not running",
        "Wazuh Manager has been unavailable for at least 1 minute."
    ),
    "WazuhManagerDaemonDown": (
        "A required Wazuh Manager daemon is down",
        "A required Wazuh Manager daemon has been down for at least 1 minute. Check the daemon label."
    ),
    "WazuhIndexerDown": (
        "Wazuh Indexer is unreachable",
        "Wazuh Indexer health endpoint has failed for at least 1 minute."
    ),
    "WazuhDashboardDown": (
        "Wazuh Dashboard is unreachable",
        "Wazuh Dashboard endpoint has failed for at least 1 minute."
    ),
    "WazuhAPIDown": (
        "Wazuh API is unreachable",
        "Wazuh API endpoint has failed for at least 1 minute."
    ),
    "WazuhPlatformMetricsMissing": (
        "Wazuh Platform metrics are missing",
        "One or more Wazuh Platform health metrics have been absent from Prometheus for at least 1 minute."
    ),
    "WazuhPlatformMetricsStale": (
        "Wazuh Platform metrics file is stale",
        "The Wazuh Platform metrics textfile has not been updated for more than 60 seconds."
    ),
}

out = []
current = None
added = set()

for line in lines:
    out.append(line)
    stripped = line.strip()

    if stripped.startswith("alertname: "):
        current = stripped.split(": ", 1)[1]

    if current in annotations and stripped.startswith("component: "):
        summary, description = annotations[current]
        out.extend([
            "            exp_annotations:",
            "              summary: " + summary,
            "              description: " + description
        ])
        added.add(current)
        current = None

missing = set(annotations) - added
if missing:
    raise RuntimeError("Could not update: " + ", ".join(sorted(missing)))

p.write_text("\n".join(out) + "\n")
print("ANNOTATIONS_ADDED:", len(added))
PY

echo "===== ANNOTATION COUNT ====="
grep -c "exp_annotations:" /tmp/wazuh-platform-alerts.test.yml
echo "===== UPDATED EXPECTATIONS ====="
grep -n -A8 "alertname: WazuhManagerDown" /tmp/wazuh-platform-alerts.test.yml
'
```

`ANNOTATIONS_ADDED: 7`、`exp_annotations:` の数も `7` でした。

## 2.3　2回目

1回目と同じコマンドで試します。

```bash
pct exec 103 -- bash -lc '
echo "===== PROMETHEUS RULE UNIT TEST ====="
promtool test rules /tmp/wazuh-platform-alerts.test.yml
echo "PROMTOOL_TEST_EXIT=$?"
'
```

```text
===== PROMETHEUS RULE UNIT TEST =====
  SUCCESS

PROMTOOL_TEST_EXIT=0
```

| 試したこと | 結果 |
|---|---|
| 正常のときに発報しない（7つ） | 合格 |
| Manager の停止 | 合格 |
| Manager のデーモンの停止 | 合格 |
| Indexer の停止 | 合格 |
| Dashboard の停止 | 合格 |
| API の停止 | 合格 |
| 数値が届かない | 合格 |
| `.prom` が古い | 合格 |

これは試験用のデータによる試験で、本番のサービスや数値は変えていません。

# 第3章　本番の値を確かめる

## 3.1　Wazuh 本体と16のルール

本番の Prometheus に、いま集めている値を問い合わせます（読み取りだけ）。

> **注意**：Python の中の文字列に `'` を使うと、`pct exec 103 -- python3 -c '…'` の外側の `'` とぶつかって、途中から bash のコマンドとして実行されてしまいます（`syntax error near unexpected token` が並びます）。次のコマンドは、Python の中で `'` を使わない形にしています。入力が `>` の続きの状態で止まったら、`Ctrl+C` で抜けてから実行します。

```bash
pct exec 103 -- python3 -c '
import json, urllib.request, urllib.parse

base = "http://127.0.0.1:9090"

def get(path, params=None):
    url = base + path
    if params:
        url += "?" + urllib.parse.urlencode(params)
    with urllib.request.urlopen(url, timeout=5) as r:
        return json.load(r)["data"]

def query(expr):
    return get("/api/v1/query", {"query": expr})["result"]

print("===== SECURITY-CORE SCRAPE =====")
for x in query("up{job=\"security-core\"}"):
    print(x["metric"].get("instance"), "UP=", x["value"][1])

print("===== WAZUH PLATFORM HEALTH =====")
for metric in ["wazuh_manager_up", "wazuh_indexer_up", "wazuh_dashboard_up", "wazuh_api_up"]:
    for x in query(metric + "{job=\"security-core\"}"):
        print(metric, "=", x["value"][1])

print("===== MANAGER DAEMONS =====")
daemons = query("wazuh_manager_daemon_up{job=\"security-core\"}")
print("DAEMON_COUNT:", len(daemons))
for x in sorted(daemons, key=lambda x: x["metric"].get("daemon", "")):
    print(x["metric"].get("daemon"), "=", x["value"][1])

print("===== PLATFORM METRICS AGE =====")
expr = "time() - node_textfile_mtime_seconds{job=\"security-core\",file=\"/var/lib/prometheus/node-exporter/wazuh_platform.prom\"}"
for x in query(expr):
    print("AGE_SECONDS:", x["value"][1])

print("===== LOADED ALERT RULES =====")
rules = get("/api/v1/rules", {"type": "alert"})
total = 0
for group in rules["groups"]:
    total += len(group["rules"])
    print("GROUP:", group["name"], "RULES:", len(group["rules"]))
    for rule in group["rules"]:
        print(rule["name"], "health=", rule.get("health"), "state=", rule.get("state"))
print("TOTAL_ALERT_RULES:", total)

print("===== ACTIVE ALERTS =====")
alerts = get("/api/v1/alerts")["alerts"]
active = [a for a in alerts if a.get("state") == "firing"]
print("FIRING_ALERT_COUNT:", len(active))
for alert in active:
    print(alert.get("labels", {}).get("alertname"), alert.get("labels", {}))
'
```

| 項目 | 実際の値 |
|---|---|
| Node Exporter（`192.168.0.220:9100`） | `UP= 1` |
| Wazuh Manager・Indexer・Dashboard・API | すべて `1` |
| Manager のデーモン | 9つすべて `1` |
| `wazuh_platform.prom` の古さ | 約16.3秒 |
| アラートのルール | 16（すべて `health=ok`・`state=inactive`） |
| 発報中のアラート | 0 |

## 3.2　Collector の値

```bash
pct exec 103 -- python3 -c '
import json, urllib.request, urllib.parse

base = "http://127.0.0.1:9090"
metrics = [
    "wazuh_collector_service_up",
    "wazuh_collector_restarts_total",
    "wazuh_collector_state_valid",
    "wazuh_collector_inode_match",
    "wazuh_collector_unread_bytes",
    "wazuh_collector_state_mtime_seconds",
]

for metric in metrics:
    params = urllib.parse.urlencode({"query": metric + "{job=\"security-core\"}"})
    url = base + "/api/v1/query?" + params
    with urllib.request.urlopen(url, timeout=5) as r:
        result = json.load(r)["data"]["result"]
    print("===== " + metric + " =====")
    if not result:
        print("MISSING")
    for item in result:
        print("value=", item["value"][1])
'
```

| メトリクス | 実際の値 |
|---|---:|
| `wazuh_collector_service_up` | 1 |
| `wazuh_collector_restarts_total` | 0 |
| `wazuh_collector_state_valid` | 1 |
| `wazuh_collector_inode_match` | 1 |
| `wazuh_collector_unread_bytes` | 0 |
| `wazuh_collector_state_mtime_seconds` | 取れている |

# おわりに

第35部で、アラートのルールを試し、本番の値を確かめました。

| 項目 | 結果 |
|---|---|
| 試験のファイル | `/tmp/wazuh-platform-alerts.test.yml`（本番のルールは変えていない） |
| ルールの試験 | `promtool test rules` で `SUCCESS`（正常の7項目・異常の7項目） |
| 1回目の失敗の理由 | 試験のファイルに期待する注釈（`exp_annotations`）がなかった |
| 本番の値 | Wazuh 本体・9つのデーモン・Collector とも正常 |
| ルール | 16すべて `ok`・`inactive`、発報 0 |
| 通知 | Alertmanager は未設定（意図して保留） |

これで、Wazuh・Collector・Prometheus のルールまでの監視の基盤ができました。次の第36部では、イベントを保存している PostgreSQL を、読み取りだけで点検します。
