---
title: "AI自律型サイバー防御システム 運用マニュアル"
subtitle: "構築マニュアル 第1巻〜第4巻（第1部〜第129部）対応版"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」（以下「本編」）で構築したシステムを、日々運用するための手順をまとめたものです。

- コマンドは、本編に載っている、構築時に実際に使ったものだけを使っています。改変していません。
- 各手順に、元になった本編の部と節を「（本編 第N部 X.Y）」の形で示します。本編は第1巻（第1部〜第27部）・第2巻（第28部〜第44部）・第3巻（第45部〜第69部）・第4巻（第70部〜）に分かれていますが、部の番号は通し番号です。背景や結果の詳しい例は本編を見てください。
- 構築の会話の中に手順がないものは、新しく作っていません。「手順なし（未対応）」と書いています。
- 時刻・inode・件数・プロセス番号などは構築時のものです。自分の環境の値に置き換えてください。

## 一般的なPCで構築した場合

本書（と構築マニュアル）は、1台の大きなサーバーに Proxmox VE を入れ、その上の仮想マシン（VM）とコンテナ（LXC）に各機能を置く構成で書いています。同じシステムは、**一般的なPC（ミニPCやデスクトップPC）を複数台組み合わせて構築することも容易です**。1つのVM・LXCを、1台のPCと考えてください。

### VM・LXCとPCの読み替え

| 本書での名前 | 本書での置き場所 | 役割 | 読み替え（例） |
|---|---|---|---|
| security-core | VM 220（192.168.0.220） | Wazuh（Manager・Indexer・Dashboard）、Collector | PC1 |
| postgresql | LXC 109（192.168.0.151） | PostgreSQL（アラートの保存） | PC2 |
| lxc-prometheus | LXC 103（192.168.0.197） | Prometheus | PC2 |
| lxc-grafana | LXC 105（192.168.0.199） | Grafana | PC2 |
| VictoriaMetrics | 既存の LXC（192.168.0.171） | メトリクスの保存 | PC2 |
| ai-defense-manager | VM 230（192.168.0.33） | AI Defense Manager | PC3 |
| ollama-gpu | VM 101（192.168.0.180） | Ollama（ローカルLLM） | PC4 |
| pve | Proxmoxホスト（192.168.0.240） | 仮想化の基盤（監視の対象の1台） | 不要（各PCがそれぞれ監視の対象になる） |

上の表は、監視と保存の役割（PostgreSQL・Prometheus・Grafana・VictoriaMetrics）を1台（PC2）にまとめた4台構成の例です。台数に余裕があれば、本書と同じように1役割を1台に分けても構いません。1台にまとめる場合も、使うポート（PostgreSQL 5432、Prometheus 9090、Grafana 3000、VictoriaMetrics 8428）は重なりません。ただし Node Exporter（9100）は1台に1つだけにし、Prometheus のジョブも1台分にまとめます。

本文の「実行先：LXC 103 lxc-prometheus」などは、その役割を置いたPC（上の例では PC2）と読み替えてください。

### 参考になるPCの構成

次の表は目安です。本書の構築環境で各VMに割り当てた量と、本編 第1部で示したWazuhの公式の目安（25〜100エージェントで 8 vCPU・8 GiB RAM・100〜200GB）をもとにしています。この台数・構成で動かしたことを確かめたものではありません。監視するサーバーの数・ログの量・保存する期間に合わせて増やしてください。

| PC | 役割 | CPU | メモリ | ディスク | 備考 |
|---|---|---|---|---|---|
| PC1 | Wazuh・Collector | 8コア以上 | 16GB以上 | SSD 250GB以上 | 本書の VM 220 と同じ量。Indexer がログを保存するため、ディスクは多めに |
| PC2 | PostgreSQL・Prometheus・Grafana・VictoriaMetrics | 4コア以上 | 16GB以上 | SSD 500GB以上 | 保存する期間に応じてディスクを増やす |
| PC3 | AI Defense Manager | 4コア以上 | 8GB以上 | SSD 100GB以上 | 本書の VM 230 と同じ量 |
| PC4 | Ollama | 8コア以上 | 32GB以上 | SSD 500GB以上 | NVIDIA のGPU（VRAM 12GB以上を目安）。本書では RTX 3090（24GB）で `qwen3:8b` を使用 |

OSは、本書と同じく Ubuntu Server 24.04 LTS を使うのが簡単です（本書では、LXCの一部が Debian 13 でした。パッケージの名前や版は同じ手順で確かめられます）。

### 読み替えるときの注意

- **Proxmox だけのコマンド**：`qm`・`pct`・`pvesm` は Proxmox のコマンドです。VMやLXCを作る手順（本編 第1部 第2〜4章、第10部 第1章など）は、各PCにOSを入れる作業に置き換えます。Proxmoxホスト自体を監視する手順（本編 第1部 第11章、第8部 第3章）は、不要です。
- **IPアドレス**：本書のIPアドレスは構築した環境の値です。各PCに固定のIPアドレスを割り当て、本文のアドレスを読み替えてください。本書では2つのネットワーク（192.168.0.0/24 と 192.168.1.0/24）を使っていますが、すべてのPCを同じネットワーク（例：192.168.0.0/24）に置いても構いません。
- **待ち受けのアドレス**：Node Exporter や中継APIなどは、そのPC自身のアドレスだけで待ち受けるように設定しています（例：`--web.listen-address=192.168.0.240:9100`）。そのPCのアドレスに置き換えてください。
- **GPU**：PC4 では、NVIDIA のドライバーを入れて `nvidia-smi` でGPUが見えることを確かめてから Ollama を入れます（Ollama の導入は、構築マニュアルの範囲より前に済んでいたため、手順は載せていません）。

## 実行先の表記

| 表記 | サーバー |
|---|---|
| pve | Proxmoxホスト（192.168.0.240） |
| security-core | VM 220（192.168.0.220 / 192.168.1.220）。Wazuh・Collector・Indexer・Relay |
| postgresql | LXC 109（192.168.0.151）。PostgreSQL |
| lxc-prometheus | LXC 103（192.168.0.197）。Prometheus |
| lxc-grafana | LXC 105（192.168.0.199）。Grafana |
| ai-defense-manager | VM 230（192.168.0.33）。AI Defense Manager |
| ollama-gpu | VM 101（192.168.0.180）。Ollama |

# 第1章　システムの構成

## 1.1　データの流れ

| 流れ | 内容 | 本編 |
|---|---|---|
| アラートの保存 | Wazuh の `alerts.json` → Collector（security-core）→ PostgreSQL `security_workbench` の `incident.alert_events` | 第3部〜第7部 |
| アラートの検索 | Wazuh → Indexer（security-core、127.0.0.1:9200）。AI用の読み取り専用ユーザー `ai-defense-reader` | 第12部・第13部 |
| サーバーの監視 | 各サーバーの Node Exporter（9100）→ Prometheus（lxc-prometheus）→ VictoriaMetrics（192.168.0.171:8428）→ Grafana（lxc-grafana:3000） | 第8部 |
| アラートの中継 | Indexer → Relay（security-core、`https://192.168.0.220:8765`、Bearer トークン、接続元は 192.168.0.33 だけ）→ AI Defense Manager | 第14部〜第16部 |
| AIの分析 | AI Defense Manager（127.0.0.1:8000、systemd）→ Ollama（192.168.0.180:11434、`qwen3:8b`）。LLM には6項目だけを伏せ字にして送る | 第11部・第12部・第16部〜第20部 |
| 分析の履歴 | AI Defense Manager → SQLite（`/opt/ai-defense-manager/data/ai-defense.db`） | 第18部・第20部 |
| Collector と Wazuh の監視 | security-core の数値を書き出すスクリプト（15秒ごと）→ Node Exporter の Textfile Collector → Prometheus（job `security-core`）→ アラートのルール16（通知は未設定） | 第33部〜第35部 |
| バックアップ | LXC 109 → `vzdump`（snapshot）→ `truenas-backup`（TrueNAS VM 100 の NFS `/mnt/backup`、`/mnt/pve/backup`）。PostgreSQL の論理バックアップのスクリプトも同じ保存先（準備中） | 第37部〜第39部 |
| 監査ログ | Wazuh Indexer の Security プラグイン → `security-auditlog-YYYY.MM.dd`（Indexer の中）。リクエストの本文は記録しない | 第24部〜第27部 |

## 1.2　主なサービスとファイル

| サーバー | サービス・ファイル | 内容 |
|---|---|---|
| security-core | `wazuh-collector`（systemd） | Collector。実行ユーザー `wazuh-collector` |
| security-core | `/usr/local/lib/wazuh-collector/collector.py` | Collector本体 |
| security-core | `/var/lib/wazuh-collector/state.json` | 読み取り位置（inode・offset）。中身は表示しない |
| security-core | `/var/ossec/logs/alerts/alerts.json` | Wazuhのアラート。毎日ローテーションし、古い日は `alerts/年/月/ossec-alerts-DD.json(.gz)` |
| security-core | `/var/ossec/logs/alerts/2026`・`2026/Nov` | Default ACL（`wazuh-collector:r-x`）を付けた。新しい日・月のファイルにも Collector の読み取りの権限が引き継がれる |
| security-core | `wazuh-collector-metrics.timer`・`wazuh-platform-metrics.timer` | Collector と Wazuh 本体の数値を15秒ごとに `/var/lib/prometheus/node-exporter/wazuh_collector.prom`・`wazuh_platform.prom` に書き出す |
| lxc-prometheus | `/etc/prometheus/rules/wazuh-collector-alerts.yml`・`wazuh-platform-alerts.yml` | アラートのルール（9＋7）。`rule_files` は `/etc/prometheus/rules/*.yml` |
| pve | `mnt-pve-backup.mount`・ストレージ `truenas-backup` | TrueNAS の NFS（`192.168.0.254:/mnt/backup`）を `/mnt/pve/backup` にマウント。`content backup`・`is_mountpoint 1` |
| pve | バックアップのジョブ `lxc109-daily` | LXC 109 を毎日 03:00 に snapshot・zstd で `truenas-backup` へ。日次7・週次4・月次3。**いまは無効** |
| pve | `/usr/local/sbin/pg-logical-backup.sh` | PostgreSQL の論理バックアップ（`pg_dumpall --globals-only` と DB ごとの `pg_dump -Fc`）。**置いただけで、まだ動かしていない** |
| security-core | `/root/ai-defense-reader.password` | Indexerの読み取り専用ユーザーのパスワード（root だけ） |
| 5台 | `prometheus-node-exporter` | Node Exporter（9100） |
| lxc-prometheus | `/etc/prometheus/prometheus.yml` | 収集のジョブと Remote Write |
| lxc-grafana | `/var/lib/grafana/dashboards/*.json` | ダッシュボード（PVE Host Overview、Integrated Infrastructure Overview） |
| security-core | `ai-defense-relay`（systemd） | Relay。実行ユーザー `ai-defense-relay`。`/opt/ai-defense-relay/relay.py` |
| security-core | `/etc/credstore/ai-defense-*` | Relay に `LoadCredential` で渡す秘密の情報（root だけ、600）。中身は表示しない |
| ai-defense-manager | `ai-defense-manager`（systemd） | AI Defense Manager の API（127.0.0.1:8000）。実行ユーザー `ai-defense` |
| ai-defense-manager | `/opt/ai-defense-manager/` | AI Defense Manager の本体 |
| ai-defense-manager | `/etc/ai-defense-manager/credentials/` | Relay の CA 証明書とトークン（`root:ai-defense`、640）。中身は表示しない |
| ai-defense-manager | `/opt/ai-defense-manager/data/ai-defense.db` | 分析の履歴（SQLite、`ai-defense` の 600） |
| pve | VM 220・230 の起動順 | VM 220 → 120秒待つ → VM 230（`onboot`・`startup`） |

# 第2章　毎日の確認

## 2.1　Collectorの状態と読み取り位置

**実行先：security-core（root）**

{{7|13.1|0}}

`ActiveState=active`、`SubState=running`、`inode_match: True`、`offset_within_file: True` であれば正常です。`NRestarts` が前の日より増えていたら、2.2のログを確認します（本編 第7部 13.1）。

## 2.2　Collectorのログ

**実行先：security-core（root）**

{{9|1.1|0}}

`PermissionError` がくり返し出ている、または `NRestarts` が増え続けているときは、第4章 4.1 へ進みます（本編 第9部 1.1）。

## 2.3　DBの件数と取り込みの遅れ

**実行先：postgresql（root）**

{{7|2.1|0}}

`latest_ingested_at` が新しくなっていることを確かめます（本編 第7部 2.1）。

取り込みの遅れは、集計用のロール `dbadmin` で測ります（パスワードは `-W` で入力します）。

{{9|8.3|0}}

通常の運転では1〜2秒程度です。遅れが大きいときは、まず2.1で読み残しがないかを確かめます（本編 第9部 第6章・第8章）。

## 2.4　サーバーの監視

**実行先：security-core（root）**

{{9|5.1|0}}

{{9|5.1|1}}

5台分のデータが返ることを確かめます（本編 第9部 5.1）。画面では、Grafana（`http://192.168.0.199:3000`）の **Dashboards → Infrastructure → Integrated Infrastructure Overview** で、5台すべてが表示されていることを確認します（本編 第8部 第11章）。

Prometheus の収集の状態は、次で確かめます。

**実行先：lxc-prometheus（root）**

{{8|4.2|2}}

すべてのジョブが `health: up` であることを確認します（本編 第8部 4.2）。

## 2.5　Wazuh

**実行先：security-core（root）**

{{9|5.2|0}}

{{9|5.4|0}}

直近のエラー・警告がないことを確かめます（本編 第9部 5.2・5.4）。

## 2.6　RelayとAI Defense Manager

**実行先：security-core（root）**

{{17|4.1|1}}

**実行先：ai-defense-manager（root）**

{{17|4.1|0}}

{{17|2.3|1}}

どちらも `enabled` で `active`、`/health` が `{"status":"ok",...}` を返せば正常です（本編 第17部）。Wazuh のアラートが取れるかは、次で確かめます（AI の分析はしません）。

**実行先：ai-defense-manager（root）**（`/opt/ai-defense-manager` で実行）

{{17|3.1|0}}

## 2.7　Indexerの監査ログ

**実行先：security-core（root）**

{{26|3.4|0}}

`AUDIT_ENABLED: True`、`LOG_REQUEST_BODY: False` であることを確かめます（本編 第26部）。監査ログのインデックスができているかは、次で確かめます。

{{27|1.2|0}}

ノードが1つのため、インデックスの状態は `yellow` になります（本編 第27部 1.3）。

## 2.8　Prometheus のアラートと監視の数値

**実行先：pve（root）**

{{35|3.1|0}}

Wazuh 本体の数値がすべて `1`、9つのデーモンがすべて `1`、16のルールが `health= ok`、`FIRING_ALERT_COUNT: 0` であれば正常です（本編 第35部 3.1）。Collector の数値は次で確かめます。

{{35|3.2|0}}

`service_up=1`・`state_valid=1`・`inode_match=1`・`unread_bytes=0` であれば正常です（本編 第35部 3.2）。

## 2.9　バックアップの保存先

**実行先：pve（root）**

{{39|2.2|1}}

`truenas-backup` が `active` で、`/mnt/pve/backup` が `192.168.0.254:/mnt/backup`（nfs）であることを確かめます（本編 第39部 2.2）。

## 2.10　定期のバックアップの結果

毎朝、前の夜の3つの定期の処理（02:00 PostgreSQL の論理バックアップ、03:00 LXC 109 のバックアップ、04:00 からの TrueNAS の ZFS のスナップショット）の結果を確かめます。

**実行先：pve（root）**

{{43|1.1|0}}

PostgreSQL のサービスが `Result=success`、`/mnt/pve/backup/postgresql/daily` にその日の世代があり、LXC 109 のバックアップの記録が `OK` であれば正常です。世代の一覧が空だったり、`dump` が見つからなかったりするときは、NFS がマウントされていないので 4.10 を見ます（本編 第43部 第1章）。

PostgreSQL のバックアップのチェックサムは次で確かめます（日付は確かめたい日にします）。

{{43|3.4|1}}

TrueNAS のスナップショットのタスクは、次で3件（日次 ID 1・週次 ID 3・月次 ID 4）あることを確かめます。TrueNAS の root のパスワードを聞かれます。

{{42|3.7|0}}

## 2.11　API の認証

AI Defense Manager の API は、トークンが無いと `401` を返します。Wazuh には通信しない確認です。

**実行先：VM 230（root）**

{{59|4.3|0}}

トークンなし・正しくないトークンが `401`、`/health` が `200` であれば正常です（本編 第59部）。

## 2.12　FSS の自動の検証

ログの改ざんを見つける FSS の検証は、`ai-defense-fss-verify.timer` で15分ごとに動きます。

**実行先：VM 230（root）**

{{66|4.2|0}}

タイマーが `active (waiting)`、サービスの最後の結果が `success`（終了 `0`）で、検証の失敗が0であれば正常です（本編 第66部）。古いアーカイブ（封印の前のもの）は `SKIP` と数えられます。

## 2.13　見張りと通知

依存するサービス（DB・Ollama・Wazuh Relay）の見張りは `ai-defense-dependency-monitor.timer` で5分ごと、障害と回復のメールを送る通知のワーカーは `ai-defense-notification-worker.timer` で1分ごとに動きます。ワーカーの実行の結果と、Outbox（送る予定の通知）・Dead Letter（送れなかった通知）を確かめます。

**実行先：VM 230（root）**

{{93|第1章|0}}

ワーカーの実行がすべて `status=ok`、送信の失敗・未確定が0、Dead Letter が0、`integrity_check` が `ok` であれば正常です（本編 第86部〜第93部）。

## 2.14　DB の日次のバックアップ

AI Defense Manager の SQLite の DB は、`ai-defense-db-backup.timer` で毎日 02:15（日本時間）に `/var/backups/ai-defense-manager/daily/` へバックアップされ、14日分が残ります。

**実行先：VM 230（root）**

{{95|第2章|2}}

サービスの最後の結果が `success`、タイマーが `active`、最新のバックアップが前の日のものであれば正常です（本編 第93部・第95部）。

# 第3章　サービスの起動と停止

## 3.1　Collectorの再起動

**実行先：security-core（root）**

{{7|1.4|0}}

再起動の後は、2.1で、保存した位置から再開していることを確かめます。DBへの接続は、新しいアラートを読んだときに行われます（本編 第6部・第7部 1.4）。

> Collector を長く止めたままにしないでください。止まっている間に日付が変わり、読みかけの古いファイルが圧縮されると、起動を拒否するようになります（第4章 4.2）。

## 3.2　Prometheusの設定の再読み込み

`prometheus.yml` を変えたときは、再起動ではなく、SIGHUP で読み込み直します。

**実行先：lxc-prometheus（root）**

{{8|4.2|1}}

本編 第8部 4.2。

## 3.3　Grafanaの再起動

**実行先：lxc-grafana（root）**

{{8|6.4|0}}

再起動の直後は3000番で待ち受けていないことがあります。少し待ってから、次で確かめます（本編 第8部 6.4）。

{{8|6.4|1}}

## 3.4　AI Defense Manager（APIサーバー）

APIサーバーは systemd のサービス `ai-defense-manager` で、自動起動します（本編 第17部）。待ち受けは `127.0.0.1:8000` だけです。

**実行先：ai-defense-manager（root）**

コードを変えたときは、再起動して読み込み直します（API が少し止まります）。

{{19|2.5|1}}

{{19|2.5|2}}

`active` と `{"status":"ok",...}` が返れば正常です。書き込めるのは `data` ディレクトリだけです（`ReadWritePaths`、本編 第18部 第4章）。

## 3.5　Relay

Relay は systemd のサービス `ai-defense-relay` で、自動起動します（本編 第14部・第17部）。

**実行先：security-core（root）**

{{14|6.1|1}}

`192.168.0.220:8765` で待ち受けていることを確かめます。TLS の確認は次のとおりです。

{{14|6.2|0}}

## 3.6　VMの起動順

Proxmox を起動すると、VM 220（Wazuh・Relay）が先に起動し、120秒待ってから VM 230 が起動します。

**実行先：pve（root）**

{{17|5.2|2}}

本編 第17部 第5章。

## 3.7　LXC 109 を手でバックアップする

構築時に試した手順です（保存先は `local`）。スナップショットを作るあいだ、LXC 109 は少し止まります。

**実行先：pve（root）**

{{37|第3章|0}}

できたアーカイブが壊れていないかは、次で確かめます（ファイル名は自分の環境の値にします）。

{{37|4.1|0}}

いまの定期のバックアップと同じ形（保存先 `truenas-backup`、一時ディレクトリ `/var/tmp`）で手でとるときは、次を使います（本編 第43部 5.4）。

{{43|5.4|0}}

別の番号の LXC に戻して試す手順（ネットワークを切ってから起動する）は、本編 第37部 第5章・第41部 第4章〜第5章にあります。`pct restore` で付けた `--net0` は、バックアップの中の設定で上書きされることがあるため、起動する前に必ず `pct config` で確かめます。

## 3.8　API のトークンの発行と失効

トークンは root 専用の CLI `/usr/local/sbin/aidm-api-token` で、発行（`issue`）・一覧（`list`）・失効（`revoke`）を行います。平文のトークンは、`--output` で指定した root 専用のファイル（`600`）に一度だけ書かれ、画面には出ません。構築時の発行は次のとおりです（有効期限30日）。

**実行先：VM 230（root）**

{{59|2.2|0}}

期限が切れる前に新しいトークンを発行し、使う側を切り替えてから、古いトークンを `revoke` します。トークンの中身は貼り付けたり、ほかの人に渡したりしないでください（本編 第57部〜第59部）。

## 3.9　Wazuh Manager の reload

`systemctl reload wazuh-manager`（`wazuh-control reload`）は、ルールだけを読み直すのではなく、`wazuh-execd` を除く Manager のデーモンを止めて起動し直します。エージェントの通信にも一時的に影響します。行う前に状態を記録し、行ったあとにエージェントが Active に戻ったことを確かめます。

**実行先：VM 220（root）**

{{69|3.2|0}}

{{69|3.3|0}}

{{69|3.4|0}}

ルールのファイルを変えたときは、先に `wazuh-analysisd -t` で検査します（本編 第69部）。

## 3.10　DB を手でバックアップする

本番の DB を変える作業の前などに、日次のバックアップのサービスを手で1回動かします。本番の DB は読み取り専用で開かれ、内容は変わりません。

**実行先：VM 230（root）**

{{95|第2章|4}}

`Result=success`・終了の状態 `0` であれば成功です。バックアップは `root:root`・`600` なので、確かめるときは root で開きます（本編 第93部・第95部）。

# 第4章　障害のときの対応

## 4.1　Collectorが PermissionError で止まる

**原因**：日付が変わって Wazuh が新しい `alerts.json` を作ったとき、Collector の読み取りACLが付いていない（本編 第9部 第1章）。

**実行先：security-core（root）**

{{9|1.3|0}}

`read_test_exit_code=0` になれば読めます。自動の再起動で戻るかを確かめます。

{{9|1.3|1}}

戻らないときは、4.2 を確認します。同じことは第2巻でも起きています（本編 第28部 2.2〜2.3）。

第2巻で、日付ごとのディレクトリ（`2026`・`2026/Nov`）に Default ACL を足し、新しく作られるファイルにも Collector の読み取りの権限が引き継がれるようにしました（本編 第31部 第3章）。年が変わって `2027` ができたあとも引き継がれるか、切り替えのあとに次で確かめます（ファイル名は日付に合わせて変えます）。

{{32|1.2|0}}

`COLLECTOR_READ_TEST_EXIT=0` であれば読めます（本編 第32部 1.2）。

## 4.2　Collectorが起動を拒否する（古いファイルが圧縮された）

**原因**：Collectorが止まっている間に、読みかけの古いファイルが圧縮（`.json.gz`）され、保存したinodeのファイルがなくなった。Collector自体は圧縮ファイルを探しません（本編 第9部 第2章〜第4章）。

この場合は、取り込んでいない日の圧縮ファイルを、Collectorの既存の処理でDBに取り込み、読み取り位置を今の `alerts.json` に進めます。手順の全体と注意は本編 第9部 第2章〜第4章にあります。ここでは主なコマンドを示します（`target_offset`・日付・件数は自分の環境の値に置き換えます）。

**1. 保存した位置が、どの日のファイルの末尾に当たるかを調べる**（実行先：security-core（root））

{{9|2.4|0}}

**2. 取り込んでいない日のファイルを Collector が読めるようにする**

{{9|3.4|0}}

{{9|3.4|2}}

**3. DBに書き込まずに検証する**

{{9|3.5|0}}

**4. 取り込んで、読み取り位置を進める**（日付が変わる直前には実行しない）

{{9|4.1|0}}

**5. 復帰の確認**

{{9|4.2|1}}

本編 第9部 第2章〜第4章。

## 4.3　Wazuhのルール40704（サービスの異常終了）が多発する

**原因の例**：LXCで、Node Exporter と一緒に入る IPMI の収集のタイマーが、デバイスがないため1分ごとに失敗している（本編 第9部 第9章）。

**実行先：対象のLXC（root）**

{{9|9.5|0}}

{{9|9.5|1}}

本編 第9部 9.3〜9.5 で、失敗しているサービスを特定する手順を確認してから止めてください。

## 4.4　AIの分析が時間切れになる

**確認**：Ollama を直接呼び、応答があるかを確かめます（本編 第12部 2.2）。

**実行先：ai-defense-manager（root）**

{{12|2.2|0}}

{{12|2.2|2}}

`{"status":"ok"}` が返らないときは、Ollama の側（VM 101）でモデルの読み込みの状態とログを確認します（本編 第12部 2.1）。Ollama を別の用途と共有している場合、モデルの読み込みが重なって遅くなることがあります。

## 4.5　AIの分析が 502 を返す

**原因の例**：AI が JSON の形は守っても、値がスキーマに合わない（構築時は `confidence` が 0〜1 ではなく `100` だった。本編 第20部 第1章）。

**実行先：ai-defense-manager（root）**

{{20|1.2|2}}

{{20|1.4|0}}

Ollama に直接たずね、返った JSON の値がスキーマ（本編 第20部 1.3 の表）に合っているかを確かめます。AI への指示（`SYSTEM_PROMPT`）を直すときは、本編 第20部 第2章の手順で、バックアップと差分の確認をしてから行います。

## 4.6　Relayから取得できない（502）

**実行先：ai-defense-manager（root）**

{{22|1.4|1}}

**実行先：security-core（root）**

{{14|6.1|1}}

TLS の検証が通り、Relay が待ち受けていれば、Relay の側から Indexer に届くかを確かめます（本編 第22部 3.2）。

{{22|3.2|0}}

## 4.7　Collectorが前のファイルを探せずに止まる

**原因の例**：保存した inode のファイルを探す途中で、入れないディレクトリに当たった。または、前のファイルが圧縮されて見つからない（本編 第28部・第29部）。

**実行先：security-core（root）**

{{28|2.1|2}}

{{28|2.4|1}}

`PermissionError` が隠しディレクトリ（名前が `.` で始まる）で出ているときは、第30部で直した Collector（隠しディレクトリを探さない）になっているかを確かめます。

{{30|2.4|0}}

`TEST: PASS` なら直っています。前のファイルが見つからないときは、保存した読み取り位置が前のファイルの最後と一致するかを、大きさ・行・チェックサムで確かめてから、読み取り位置を書き換えます。手順は本編 第29部 第1章〜第2章にあります（4.2 の方法とは別の方法です）。

## 4.8　Wazuh 本体の数値が更新されない

**原因の例**：数値を書き出すスクリプトが時間切れで失敗している。構築時は、`wazuh-control status` がロックを最大60秒待つために10秒を超えて失敗したため、PID ファイルを見る作りに直しました（本編 第34部 第3章〜第4章）。

**実行先：security-core（root）**

{{34|4.3|1}}

`Result=success` で、`.prom` ファイルの時刻が15秒ごとに進んでいれば正常です。Prometheus では `WazuhPlatformMetricsStale` が発報します。

## 4.9　バックアップの NFS がマウントされていない

**実行先：pve（root）**

{{39|1.4|0}}

`Type=nfs`・`ActiveState=active`・`SubState=mounted` を確かめます。構築時は、NFS の手でのマウントが `Cannot allocate memory` で2回失敗し、3回目に成功しました（原因は不明、本編 第38部 第3章）。`truenas-backup` は `is_mountpoint 1` なので、マウントされていないときはバックアップを書きません。

**原因の例**：Proxmox を再起動したとき、TrueNAS（VM 100）が起動する前に NFS のマウントが始まり、90秒でタイムアウトした（本編 第43部 第2章）。いまは `truenas-nfs-ready.service` が VM 100 の起動と NFSv3 の応答を最大900秒待ってからマウントします。待つ時間を過ぎたときや、手でマウントし直すときは、次で TrueNAS の用意を確かめてからマウントします。

{{43|3.2|0}}

{{43|3.3|0}}

> マウントされていない間は、ローカルの `/mnt/pve/backup` にファイルを作らないでください。

## 4.10　LXC 109 のバックアップが `Permission denied` で失敗する

**原因の例**：一時ディレクトリが NFS の `dump/`（`0700 root:root`）の下に作られ、非特権の LXC のファイルを読む `tar`（UID 100000）がそこに届かない（本編 第43部 第4章）。ジョブ `lxc109-daily` に `tmpdir: /var/tmp` が入っているかを確かめます。

**実行先：pve（root）**

{{44|1.1|0}}

`tmpdir` が無いときは、本編 第43部 5.2 の手順で設定し直します。`dump/` の権限を緩めたり、TrueNAS の ACL を変えたりはしません。

## 4.11　FSS の検証で封印のタグが0になる

**原因の例**：FSS の鍵を作るより前からある journal のファイルを使い続けている。journald を再起動しても、既存のファイルには封印の印が付かない（本編 第64部）。`journalctl --rotate` で新しいファイルを作ると、`SEALED`・`SEALED_CONTINUOUS` が付き、タグが作られます。

**実行先：VM 230（root）**

{{64|第3章|0}}

検証の鍵は VM 230 の外（`pve` の `/root/fss-verification-key-20261124.txt`）に保管しています。`pve` の systemd 252 では検証できないので、別のホストで確かめるときは VM 240（systemd 255）を使います（本編 第65部）。

## 4.12　API が `/health` に答えない（再起動の直後）

再起動の直後（数ミリ秒〜十数ミリ秒）は、Uvicorn がまだ待ち受けていないので `HTTP 000` になることがあります。すぐに再起動を繰り返さず、少し待ってから確かめます（本編 第50部・第54部・第59部）。ソースを書き換えたあとに起動しないときは、ファイルが `root:ai-defense`・`640` になっているかを確かめます（`root:root` だとサービスのユーザーが読めない。本編 第54部）。

## 4.13　Wazuh Manager が起動しない（`wazuh-apid` の PID ファイルが残っている）

**症状**：VM 230 で Wazuh のイベントが0件になる。`wazuh-manager` が `failed` で、`wazuh-apid` の起動に失敗している。

**確認**：残った PID ファイルと、動いているプロセスを照らし合わせます。

**実行先：VM 220（root）**

{{74|3.1|0}}

対応するプロセスが無い PID ファイル、または別のプロセスに使い回された PID を指すファイルだけを消してから、Manager を1回だけ起動します。手順は本編 第74部 第3章〜第4章を見てください。

## 4.14　通知のメールが届かない

**確認**：2.13 の手順で、Outbox に `pending` や `dead_letter` が残っていないかを確かめます。送信の失敗は、間隔を伸ばしながら最大5回やり直し、そのあと Dead Letter に移ります。エラーの記録は `smtp_runtimeerror` などの種類だけで、SMTP の応答の本文は残りません。

**実行先：VM 230（root）**

{{92|3.5|1}}

Postfix（`192.168.0.155`）が起動しているか、VM 230 から 587番に TLS でつながるかは、本編 第89部 第4章の手順で確かめます。Postfix が起動のときに `inet_interfaces` のアドレスが無くて失敗する件は、本編 第89部 第3章で直しています（本編 第89部〜第92部）。

## 4.15　API の `/ready` が 404 になる（新しいコードが入っていない）

**確認**：動いている API のプロセスの起動の時刻と、ソースの更新の時刻を比べます。

**実行先：VM 230（root）**

{{95|1.2|0}}

ソースのほうが新しければ、動いているプロセスは古いコードのままです。ファイルを置き換えても、再起動するまで反映されません。構築の記録の範囲では、本番の API のサービスの再起動による反映は行っていません。新しいコードは、本編 第96部〜第129部のシャドウの環境で確かめてあります。なお、第110部・第112部の時点で本番の API のプロセスは PID 728 に変わっていますが、その再起動の操作は記録にありません。本番のトークンには主体の ID（`principal_id`）が無く、主体の ID の仕組み（第104部〜第109部）は本番には入っていません。シャドウのファイルをそのまま本番に上書きせず、必要な変更だけを選んで入れます（第110部）。

# 第5章　設定を変えるときの注意

| 対象 | 注意 | 本編 |
|---|---|---|
| Collector の本体 | 反映の前にハッシュとバックアップを取り、テスト用のコピーで確かめてから、一度に置き換える。ファイルを置き換えても、再起動するまで動いているプロセスは古いコードのまま | 第5部・第7部 |
| Prometheus のジョブ | バックアップを取ってから追加し、`promtool check config` で確かめて、`systemctl reload prometheus` で読み込み直す | 第8部 |
| Node Exporter | 入れるときは一時的にマスクし、待ち受けを自分の `vmbr0` 側のアドレスに限ってから起動する。マスクの解除は `--runtime` を付ける | 第8部 |
| Grafana のダッシュボード | `/var/lib/grafana/dashboards` にJSONを置けば自動で読み込まれる。所有者を `grafana` にする | 第8部 |
| Indexer のロール・ユーザー | `securityadmin.sh -f` はその種類の設定を丸ごと置き換える。必ず今の設定（バックアップ）に追加分を足したファイルを反映し、反映後にバックアップと比べて欠けがないかを確かめる | 第13部 |
| AI Defense Manager | アプリのファイルは `root:ai-defense`・`640`。実行ユーザーは書き込めないため、構文の確認は `__pycache__` を作らない方法で行う。変える前にバックアップを取り、`diff -u` で差分を確かめてから再起動する | 第11部・第12部・第19部・第20部 |
| LLM に送る内容 | 送る項目は6つだけ（`event_id`・`observed_at`・`severity`・`rule_id`・`event_category`・`event_summary`）。要約は `event_sanitizer.py` で伏せ字にする。項目を足すときは、モックのテストで送信の内容を確かめる | 第19部・第20部 |
| Indexer の YAML | 動いている Indexer の設定と、ディスクの上の `internal_users.yml`・`roles.yml` は一致していない。ディスクの YAML をそのまま `securityadmin.sh` で適用し直すと `ai-defense-reader` が消え、Relay が止まる | 第22部 |
| Indexer の監査の設定 | 動いている設定は `.opendistro_security` の文書 `audit` にある。`opensearch.yml` を書き換えても反映されない。監査の API の PATCH で、変える項目だけを変える（`PUT` は全体を置き換えるので使わない） | 第26部 |
| Collector の探索 | `find_inode_file()` は隠しディレクトリを探さない（第30部で変更）。本物のアラートの置き場を隠しディレクトリにしない | 第30部 |
| Prometheus のルール | `/etc/prometheus/rules/` にファイルを足す。`promtool` は `pct exec 103 -- bash -lc '…'` で実行する（直接では PATH にない）。足す前に `promtool check rules`・`check config`、`promtool test rules` で試してから `systemctl reload prometheus`（PID は変わらない） | 第33部〜第35部 |
| 監視のスクリプト | 数値だけを一時ファイルに書いてから置き換える。Wazuh の状態は `wazuh-control` ではなく PID ファイルで見る（ロックに触れない） | 第33部・第34部 |
| LXC の復元の試験 | `pct restore` の `--net0` はバックアップの設定で上書きされることがある。本番と IP が重ならないよう、起動の前に `pct set` で `link_down=1`・`ip=manual`・`onboot 0` にする | 第37部 |
| TrueNAS の NFS | Proxmox の root からの書き込みは、NFS の共有の Maproot（`root` / `builtin_administrators`）で許している。共有のディレクトリは `root:root`・`755` | 第38部 |
| バックアップの対象 | TrueNAS（VM 100）は、自分の NFS（`truenas-backup`）へバックアップしない | 第39部 |
| TrueNAS の操作 | TrueNAS の SSH は使わず、Proxmox から HTTPS の API（`--user root`、パスワードはその場で入力）で操作する。TrueNAS CORE 12 のスナップショットは `/zfs/snapshot`、定期のタスクは `/pool/snapshottask`。タスクを作る POST は1件ずつ実行し、作ったあとに一覧で重複がないかを確かめる | 第42部 |
| バックアップの権限 | `dump/` は `0700 root:root`、PostgreSQL のバックアップは `0700`・`0600`。LXC のバックアップの一時ディレクトリは、ジョブの `tmpdir: /var/tmp`（ローカル）にする | 第42部・第43部 |
| PostgreSQL のバックアップのスクリプト | 週次・月次は一時ディレクトリに作ってから `mv -T` で公開する。同じ日に再実行すると、日次を確かめて足りない世代だけを作る。スクリプトの中の行をシェルで直接打たない | 第40部 |
| NFS のマウント | `mnt-pve-backup.mount` は `truenas-nfs-ready.service` のあとに動く（`Requires`・`After`）。`pve-guests.service` の完了を待つ方式にはしない（起動に約29分かかる） | 第43部 |
| LLM に渡す入力 | Wazuh のアラートは、Relay と VM 230 の両方で7項目（`timestamp`・`rule.id`・`rule.level`・`rule.groups`・`rule.description`・`decoder.name`・`agent.id`）に絞る。AI に送るのは6項目。分類は `rule.groups` を使う | 第46部〜第49部 |
| LLM の出力と承認 | `summary`・`reasoning` は伏せ字にして 2,000・4,000 文字に制限。`no_action` のほかはサーバーの側で必ず承認が要る。LLM の値は信じない | 第54部 |
| AI Defense Manager のソース | 書き換えたら `root:ai-defense`・`640` に戻す。変える前に控えを作る（Git は無い） | 第48部・第54部 |
| Relay のソース | `relay.py` は `root:ai-defense-relay`・`640`。正規表現を使うなら `import re` を確かめる。許可するクライアントは `192.168.0.221` | 第49部〜第52部 |
| VM 230 のアドレス | `192.168.0.221/24`（Netplan で固定、DHCP は使わない）。変えるときは Relay の `ALLOWED_CLIENT` も直す | 第50部 |
| API の制限 | Uvicorn の同時の接続 8・バックログ 32・Keep-Alive 5秒（systemd の drop-in）、AI の分析は同時に1件、本文は 256KiB まで | 第55部 |
| API の認証 | `read`・`analyze` のスコープ。トークンは SHA-256 のハッシュだけを DB に保存。`/docs`・`/redoc`・`/openapi.json` は無効 | 第57部〜第59部 |
| API のエラー | `422` は `{"detail":"Invalid request"}` だけを返す。例外の内容を応答やログに出さない | 第60部 |
| journald | `/etc/systemd/journald.conf.d/60-ai-defense-retention.conf`（512MB・空き2GB・ファイル64MB）。ログは消さない | 第61部 |
| FSS | 封印の鍵は VM 230 の journal のディレクトリ（`600`）。検証の鍵は VM の外に置く。鍵を作り直すと前の検証の鍵では確かめられない | 第62部〜第66部 |
| Wazuh のローカルのルール | `local_rules.xml` の最上位の `<group>` は1つにする。変える前に隔離した環境（`wazuh-analysisd -t -D`）で確かめ、置き換えたら本番でも `-t` を行う | 第67部〜第69部 |
| AI 防御のエージェント | 読み取りと分析だけ。防御の操作は `ActionProposal`（承認が要る、`PENDING`）を通す。IP の遮断は同じ相関のまとまりの証拠2件・重大度 high 以上・信頼度 0.90 以上 | 第70部・第71部 |
| 承認と実行 | 防御の操作は承認（`approve` のスコープ）と実行の記録（`execution_records`）を分ける。状態の移りはサーバーの側で検査し、取り消し・時間切れ・回復の解決を記録する。時間切れの監視は1分ごとのタイマー | 第76部〜第83部 |
| 見張り | `ai-defense-dependency-monitor` の drop-in で `ReadWritePaths=/opt/ai-defense-manager/data` を許す（WAL の付属のファイルのため）。履歴は `--history-db`、通知の登録は `--enqueue-notifications` | 第86部・第87部・第91部 |
| 通知のメール | SMTP の設定と認証情報は `/etc/ai-defense-manager/smtp.env`（`root:ai-defense`・`640`）。パスワードは画面に出さない入力で保存し、ファイルの中身を表示しない。証明書で確かめる名前は `AIDM_SMTP_TLS_SERVER_NAME`。環境ファイルに `\n` という文字を書き込まない | 第90部・第91部 |
| Postfix | VM 230 は `mynetworks` に入れず、SMTP AUTH で中継する。送り元 `noreply@easywrider.com` は `smtpd_sender_login_maps` で認証のユーザーに結び付ける | 第90部 |
| DB のバックアップ | systemd の `CapabilityBoundingSet` は `CAP_DAC_READ_SEARCH`・`CAP_DAC_OVERRIDE`・`CAP_CHOWN` だけ。バックアップのあと WAL・SHM の持ち主を `ai-defense` に戻す。単純なファイルのコピーはしない | 第93部 |
| シャドウの環境 | DB のパスは `analysis_history.py` に決め打ち。ポートだけ変えて起動すると本番の DB につながる。トークンを発行するときは、読み込んだモジュールと DB のパスがシャドウのものかを先に確かめる | 第96部・第97部 |
| VM 230 の SSH | パスワードの認証と root のログインは禁止（`/etc/ssh/sshd_config.d/00-local-hardening.conf`）。SSH の設定を変えるときは、root のコンソールを開いたまま、`sshd -t`・`sshd -T` で確かめてから reload する | 第21部 |

# 第6章　残っている課題とリスク

| 区分 | 内容 | 本編 |
|---|---|---|
| 対応済み | 日付ごとのディレクトリに Default ACL を足し、新しい `alerts.json` にも Collector の読み取りの権限が引き継がれるようにした | 第31部・第32部 |
| 一部対応 | `alerts` の中に root 専用の隠しディレクトリ `.acl-inheritance-test.bkv8vd` が残っている。Collector は探さないように直した（ディレクトリは残したまま） | 第9部・第30部 |
| リスク・未対応 | Collector は圧縮ファイル（`.json.gz`）を探さない。止まっている間に圧縮されると、4.2 の手順が必要 | 第7部・第9部 |
| 方針 | security-core にOSのファイアウォールがない（ufw・nftables・firewalld すべて無効）。対策は行わない | 第13部 |
| 未対応 | `app/api/analysis.py` の所有者・権限をほかのファイルにそろえていない | 第12部 |
| 一部対応 | バックアップの保存先として TrueNAS の NFS（`truenas-backup`）を登録した。ただし TrueNAS は同じ Proxmox のホストの上にあり、ホストごとの故障には備えていない | 第38部・第39部 |
| 一部対応 | TrueNAS（VM 100）はバックアップの保存先として使う。TrueNAS 自身の守り方は未定 | 第38部・第39部 |
| 未対応 | security-core の `/root` に、Indexer 用のハッシュ・記録・定義のファイルが残っている | 第13部 |
| 未対応 | Relay の relay.py には、手順の記録がない変更（ログの形・同時処理の上限8）が入っている | 第14部・第22部 |
| 未対応 | 保存済みの分析の履歴（第20部より前の分）は伏せ字にしていない（点検では該当なし） | 第20部 |
| 対応済み | Indexer の監査ログを `internal_opensearch` に保存し、リクエストの本文を記録しないようにした | 第25部〜第27部 |
| 未対応 | Collector の `safe_text()` は形を整えるだけで、`rule.description` などに入った秘密の情報を除く処理ではない | 第28部 |
| 対応済み | Wazuh のログの切り替えの方式を確かめた（`wazuh-monitord` が毎日切り替えて圧縮。`copytruncate` ではない）。11月17日・18日の欠けたイベント1,898件を復旧した | 第31部・第32部 |
| 未対応 | `ai-defense-reader` に標準のロール `own_index` が付いている（同じ名前のインデックスはない） | 第23部 |
| 対応済み | VM 230 の SSH を公開鍵の認証に切り替え、パスワードの認証と root のログインを禁止した | 第21部 |
| 対応済み | AI Defense Manager の API を systemd のサービスにした | 第17部 |
| 未対応 | Prometheus のアラートは通知されない（Alertmanager は未設定） | 第33部〜第35部 |
| 未対応 | PostgreSQL の WAL のアーカイブがなく、好きな時点に戻す復旧（PITR）はできない | 第36部 |
| 対応済み | PostgreSQL の論理バックアップ（毎日 02:00）と LXC 109 のバックアップ（毎日 03:00）を自動にし、復元の試験（CTID 310）で17個の DB の構造が本番と同じことを確かめた | 第40部・第41部・第44部 |
| 対応済み | TrueNAS の `backup` データセットに ZFS のスナップショットのタスク（日次・週次・月次）を作った。ただし同じプールの上なので、ディスクの故障や TrueNAS 本体を失ったときの備えにはならない | 第42部 |
| 対応済み | 再起動のときに TrueNAS より先に NFS をマウントしてしまう問題、LXC 109 のバックアップが UID 100000 の権限で失敗する問題を直した | 第43部 |
| 方針 | 復元の試験の CTID 310 は、ネットワークを切ったまま残す | 第44部 |
| 未対応 | ホストの負荷が高くなる（ロードアベレージ 137、VM 101 の `llama-server` など）ことがある | 第43部 |
| 対応済み | Wazuh の `ossec.conf` の XML の壊れ（2つ目の `<ossec_config>`）と、`local_rules.xml` の壊れ（最上位の `<group>` が2つ）を直した | 第45部・第67部〜第69部 |
| 対応済み | API にトークンによる認証を入れ、ドキュメントの API を無効にした | 第57部〜第59部 |
| 対応済み | VM 230 の journal に FSS の封印を入れ、15分ごとに自動で検証している | 第62部〜第66部 |
| 未対応 | FSS の検証の結果を Wazuh に知らせる経路が無い（VM 230 に Wazuh のエージェントが無い） | 第66部 |
| 方針 | VM 230 の中にファイアウォールは入れない。IPv6 はグローバルのアドレス | 第56部 |
| 方針 | FSS の検証の鍵の元のファイル（VM 230 の `/root`）と、`pve` の `authorized_keys` の VM 230 の移すための鍵は残す | 第63部 |
| 未対応 | Wazuh のイベントから IP アドレスを除いたので、IP による相関はできない | 第48部・第71部 |
| 対応済み | AI 防御の5つのエージェント（ログの分析・脅威の分析・相関・防御の判断・レポート）を統括に組み込み、分析の API につないだ | 第72部・第94部 |
| 未対応 | 動いている API のプロセスは、第85部以降の変更（`/ready`・見張りの API・SecurityReportAgent など）を読み込んでいない（再起動による反映は未実施） | 第95部 |
| 未対応 | FSS の検証で、11月24日に作られた3つのアーカイブが最初の TAG で失敗し続け、15分ごとの検証が `failed` になる | 第84部 |
| 対応済み | AI Defense Manager の DB を毎日バックアップする（14日分）。ただし保存先は同じ VM の中 | 第93部 |
| 対応済み | 依存するサービスの障害と回復をメールで通知する（Postfix → 上流の中継）。中継のサーバーは1台だけ | 第88部〜第92部 |
| 未対応 | `/var/tmp/ai-defense-manager-shadow` が残っている。シャドウの DB には本番のトークンのハッシュが入っている。シャドウの API（`127.0.0.1:8001`）のプロセスは止まっている（第115部） | 第96部〜第98部・第115部 |
| 未対応 | シャドウの環境だけにある変更（実行の検証の表と API・`verify` と `execute` のスコープ・トークンの主体の ID・実行の API・ドライランのサービスと API・`action_type` の型の検査・DB の初期化と実行ゲートウェイのトランザクションの扱い・通知のワーカーの時間の予算と 180秒のリース）は本番に入っていない。実行の API は実際のファイアウォールにつながっていない | 第100部〜第129部 |
| 未対応 | 本番のトークン3件に主体の ID が無い（主体の ID の仕組みを入れる前に、役割ごとに割り当てる） | 第118部 |
| 対応済み | シャドウの検証の途中で本番の DB に誤って登録したトークンを失効させた（失効の行は残る） | 第97部 |
| 未対応 | API のトークンの有効期限は30日（期限の前に発行し直す） | 第59部 |
| 方針 | LVM-thin の自動の拡張は設定しない（VG の空きは 16GiB。PVE のディスクを増やす予定はない） | 第41部 |
| 未対応 | `pvesm status` のたびに `windows_d/windows_d` の LVM のエラーが出る | 第37部・第38部 |
| 未対応 | `local` に LXC 109 のバックアップが3つ残っている（本番と同じ NVMe の上） | 第37部 |
| 未対応 | `/opt/nvidia-lxc-570`（LXC 208・209 が使う）は LXC のバックアップに入らない | 第39部 |
